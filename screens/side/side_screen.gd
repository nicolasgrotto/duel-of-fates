extends Node2D

const EFFECTS: EffectsConfig = preload("res://data/balance/effects_config.tres")
const POWER_VFX: PowerVfxConfig = preload("res://data/balance/power_vfx_config.tres")
const PALETTE: UiPalette = preload("res://ui/palette.tres")
const THEME: Theme = preload("res://ui/theme/main_theme.tres")
const PRACTICE: SideLevelData = preload("res://data/side/levels/proving_ground.tres")
const DEFAULT_CHARACTER: CharacterData = preload("res://data/characters/heron/heron.tres")
const TOUCH_LAYOUT: TouchLayoutData = preload("res://data/touch/duel.tres")
const SCREEN_LAYER: int = 30
const SideObjectiveTracker = preload("res://presentation/side/side_objective_tracker.gd")
const CARD_TOP: float = 30.0
const SideTelegraphs = preload("res://presentation/side/side_telegraphs.gd")
const TELEGRAPH_DEPTH: int = 24
const SideSectionData = preload("res://data/side/side_section_data.gd")
const MIX: MusicMixData = preload("res://data/audio/music_mix.tres")
const ROUTES: Resource = preload("res://data/audio/screen_music.tres")

var sim: SideSimulation
var mode: SideMode
var runner: SideTickRunner
var _camera: SideCamera
var _views: Array[FighterView] = []
var _debug: SideDebug
var _debug_label: Label
var _hint: Label
var _card: ObjectiveCard
var _tracker: SideObjectiveTracker = SideObjectiveTracker.new()
var _bars: Array[HudBar] = []
var _terrain: SideTerrain
var _boss_hud: VBoxContainer
var _boss_health: HudBar
var _boss_name: Label
var _result_open: bool = false
var _hint_step: int = -2
var _audio: DuelAudio
var _boss_music: bool = false


func _ready() -> void:
	_open_direct.call_deferred()


func _open_direct() -> void:
	if sim == null:
		open({})


func open(params: Dictionary) -> void:
	if sim != null:
		return
	mode = params.get("mode") as SideMode
	if mode == null:
		var loadout: SideLoadout = SideLoadout.new()
		loadout.powers.assign(params.get("powers", []))
		loadout.flow_level = params.get("flow_level", 0)
		loadout.costume = params.get("costume")
		loadout.blade_color = params.get("blade_color", Color.TRANSPARENT)
		mode = SideMode.new(params.get("level", PRACTICE), params.get("character", DEFAULT_CHARACTER), loadout)
	var level: SideLevelData = mode.data
	sim = mode.create_simulation(params.get("checkpoint", {}))
	runner = SideTickRunner.new()
	var controllers: Array[FighterController] = [PlayerController.new(0)]
	for index in range(1, sim.actor_count):
		var enemy: SideEnemyData = sim.slot_data(index)
		if enemy.tactic == SideEnemyData.Tactic.BOSS:
			controllers.append(AiController.new(level.boss_difficulty, enemy.character.ai_profile, sim.seed_value + controllers.size()))
		else:
			controllers.append(SideEnemyController.new(enemy))
	runner.begin(sim, controllers)
	runner.objective = _tracker
	_tracker.announced.connect(_on_announced)
	add_child(runner)
	_build_world()
	_build_hud()
	if DisplayServer.get_name() != "headless":
		TouchLayer.show_layout(TOUCH_LAYOUT, _touch_condition)
		InputDevice.device_changed.connect(_on_device_changed)
	runner.ticked.connect(_on_tick)
	_refresh()
	AudioDirector.play_music(screen_music())
	AudioDirector.play_ambience(screen_ambience())
	_update_music()


func _build_world() -> void:
	var stage: PixelStage = PixelStage.new(EFFECTS.units_per_pixel)
	stage.snap_to_screen = true
	stage.viewport.world_2d = World2D.new()
	add_child(stage)
	var world: Node2D = Node2D.new()
	stage.viewport.add_child(world)
	var backdrop: Node = sim.level.arena.scene.instantiate()
	for node in backdrop.get_children():
		if node is CanvasItem and not node is Parallax2D:
			(node as CanvasItem).hide()
	world.add_child(backdrop)
	var ambient: CanvasModulate = CanvasModulate.new()
	ambient.color = sim.level.arena.ambient
	world.add_child(ambient)
	_terrain = SideTerrain.new()
	_terrain.level = sim.level
	_terrain.sim = sim
	world.add_child(_terrain)
	_terrain.refresh()
	var glow: CanvasLayer = CanvasLayer.new()
	glow.layer = 2
	glow.follow_viewport_enabled = true
	stage.viewport.add_child(glow)
	_camera = SideCamera.new()
	_camera.base_zoom = get_viewport_rect().size.y / (EFFECTS.units_per_pixel * EFFECTS.neutral_grid_height)
	_camera.zoom = Vector2.ONE * _camera.base_zoom
	_camera.config = EFFECTS
	add_child(_camera)
	_camera.make_current()
	_camera.start(sim)
	stage.rig = _camera
	_build_fighters(world, glow)
	_build_effects(world, glow, ambient)
	var telegraphs: SideTelegraphs = SideTelegraphs.new()
	telegraphs.sim = sim
	telegraphs.z_index = TELEGRAPH_DEPTH
	world.add_child(telegraphs)
	_debug = SideDebug.new()
	_debug.z_index = 26
	_debug.sim = sim
	_debug.visible = false
	world.add_child(_debug)


func _build_fighters(world: Node2D, glow: CanvasLayer) -> void:
	for index in sim.actor_count:
		var actor: FighterState = sim.fighters[index]
		var view: SideFighterView = SideFighterView.new()
		view.reflect_seconds = sim.settings.reflect_pose_seconds
		view.show_finishers = Settings.show_finishers
		view.reduced_effects = Settings.reduced_effects
		world.add_child(view)
		var template: SideEnemyData = sim.slot_data(index)
		var outfit_index: int = template.outfit_index if index > 0 else 0
		var costume: CostumeData = actor.character.costumes[clampi(outfit_index, 0, actor.character.costumes.size() - 1)]
		if index == 0 and mode.loadout.costume != null:
			costume = mode.loadout.costume
		view.setup(actor, sim.opponent_of(actor), runner, EFFECTS, glow, costume, false)
		if index == 0 and mode.loadout.blade_color.a > 0.0:
			view.set_blade_color(mode.loadout.blade_color)
		if index > 0 and template.armored:
			view.add_armor(template.tactic)
		runner.combat_event.connect(view.on_event)
		_views.append(view)
	_update_views()


func _build_effects(world: Node2D, glow: CanvasLayer, ambient: CanvasModulate) -> void:
	var colors: Array[Color] = []
	for view in _views:
		colors.append(view.blade.color)
	colors.append(colors[0])
	var debris: DebrisLayer = DebrisLayer.new()
	debris.config = POWER_VFX
	debris.reduced = Settings.reduced_effects
	world.add_child(debris)
	var powers: SidePowerView = SidePowerView.new()
	powers.vfx = POWER_VFX
	powers.debris = debris
	powers.reduced = Settings.reduced_effects
	powers.ambient = ambient
	powers.base_ambient = ambient.color
	powers.attach(sim)
	powers.blade_colors.assign(colors)
	glow.add_child(powers)
	var hits: EffectsDirector = EffectsDirector.new()
	hits.config = EFFECTS
	hits.sim = sim
	hits.reduced = Settings.reduced_effects
	hits.blade_colors.assign(colors)
	hits.z_index = 20
	glow.add_child(hits)
	var screen: ScreenEffects = ScreenEffects.new()
	screen.layer = SCREEN_LAYER
	add_child(screen)
	screen.setup(EFFECTS)
	var rumble: DuelRumble = DuelRumble.new()
	add_child(rumble)
	rumble.setup([DuelSetup.ControllerKind.PLAYER], [0])
	var audio: DuelAudio = DuelAudio.new()
	audio.focused = true
	audio.climax_follows_floor = false
	_audio = audio
	add_child(audio)
	var consumers: Array[FighterView] = link_layers(sim, runner, _views, debris, powers, hits, _camera, screen, rumble, audio)
	audio.setup(sim, consumers, 0, sim.actor_count)
	runner.combat_event.connect(_play_event.bind(audio))


static func link_layers(simulation: SideSimulation, ticks: SideTickRunner, views: Array[FighterView], debris: DebrisLayer, powers: SidePowerView, hits: EffectsDirector, camera: SideCamera, screen: ScreenEffects, rumble: DuelRumble, audio: DuelAudio) -> Array[FighterView]:
	var consumers: Array[FighterView] = views.duplicate()
	consumers.append(views[0])
	debris.arena = simulation.level.arena
	debris.views = consumers
	debris.sim = simulation
	powers.views.assign(consumers)
	hits.views.assign(consumers)
	audio.views = consumers
	ticks.combat_event.connect(debris.on_event)
	ticks.combat_event.connect(powers.on_event)
	ticks.combat_event.connect(hits.on_event)
	ticks.ticked.connect(audio.on_ticked)
	hits.camera_impulse.connect(camera.impulse)
	hits.screen_flash.connect(screen.flash)
	hits.rumbled.connect(rumble.on_rumbled)
	return consumers


func _play_event(event: CombatEvent, audio: DuelAudio) -> void:
	if event.type != CombatEvent.Type.DEATH or sim.boss_engaged:
		audio.on_event(event)


func _build_hud() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var panel: VBoxContainer = VBoxContainer.new()
	panel.theme = THEME
	panel.position = Vector2(50.0, 35.0)
	panel.custom_minimum_size.x = 370.0
	layer.add_child(panel)
	var top: CenterContainer = CenterContainer.new()
	top.theme = THEME
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = CARD_TOP
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(top)
	_card = ObjectiveCard.new()
	top.add_child(_card)
	for color in [PALETTE.text, PALETTE.accent, PALETTE.aurora]:
		var bar: HudBar = HudBar.new()
		bar.custom_minimum_size.y = 10.0
		bar.fill_color = color
		bar.ghost_ratio = 0.0
		panel.add_child(bar)
		_bars.append(bar)
	_hint = Label.new()
	_hint.theme_type_variation = &"MenuItemLabel"
	panel.add_child(_hint)
	_debug_label = Label.new()
	_debug_label.theme_type_variation = &"HintLabel"
	_debug_label.visible = false
	panel.add_child(_debug_label)
	if sim.boss_index() > 0 or _has_boss_section():
		_build_boss_hud(layer)


func _has_boss_section() -> bool:
	for section in sim.sections:
		if section.objective != null and section.objective.kind == SideSimulation.SideObjectiveData.Kind.BOSS:
			return true
	return false


func _build_boss_hud(layer: CanvasLayer) -> void:
	var margin: MarginContainer = MarginContainer.new()
	margin.theme = THEME
	layer.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	margin.offset_left = -440.0
	margin.offset_right = -50.0
	margin.offset_top = 35.0
	_boss_hud = VBoxContainer.new()
	margin.add_child(_boss_hud)
	var name_label: Label = Label.new()
	name_label.theme_type_variation = &"HudNameLabel"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	name_label.text = tr(sim.fighters[SideSimulation.BOSS_INDEX].character.name_key)
	_boss_name = name_label
	_boss_hud.add_child(name_label)
	_boss_health = HudBar.new()
	_boss_health.custom_minimum_size.y = 12.0
	_boss_health.fill_color = PALETTE.danger
	_boss_health.ghost_ratio = 0.0
	_boss_health.anchored_right = true
	_boss_hud.add_child(_boss_health)


func _on_tick() -> void:
	mode.remember_checkpoint(sim)
	_update_views()
	_terrain.refresh()
	_refresh()
	_update_music()
	if sim.completed and not _result_open:
		_result_open = true
		mode.finish(sim)
		_play_vignette()
		if not mode.external:
			SceneRouter.push(&"side_overlay", {"mode": mode, "result": mode.result})


func _update_views() -> void:
	for index in _views.size():
		var view: FighterView = _views[index]
		var target: FighterState = sim.target_of(view.fighter)
		view.opponent = sim.opponent_of(view.fighter)
		view.rival = null if target == null else _views[target.index]
		view.on_ticked()


func _refresh() -> void:
	_bars[0].ratio = sim.player.health_ratio()
	_bars[1].ratio = sim.player.vigor_ratio()
	_bars[2].ratio = sim.player.flow / sim.config.flow.maximum
	for bar in _bars:
		bar.queue_redraw()
	if _boss_hud != null:
		var boss: int = sim.boss_index()
		_boss_hud.visible = sim.boss_engaged and boss > 0
		if boss > 0:
			_boss_name.text = tr(sim.fighters[boss].character.name_key)
			_boss_health.ratio = sim.fighters[boss].health_ratio()
		_boss_health.queue_redraw()
	_refresh_card()
	_refresh_hint()
	if _debug_label.visible:
		_debug_label.text = "%d FPS  tick %d  checkpoint %d  drops %d  falls %d\nsection %d/%d  objective %s  devices %s  overflow %d" % [Engine.get_frames_per_second(), sim.tick, sim.checkpoint, sim.platform_drops, sim.pit_falls, sim.section + 1, sim.sections.size(), _tracker.progress_line(), str(sim.device_on), sim.event_overflows]


func _refresh_card() -> void:
	if _card == null:
		return
	if _tracker.text.is_empty():
		_tracker.on_tick(sim)
	var tone: ObjectiveCard.Tone = ObjectiveCard.Tone.DANGER if _tracker.urgent else ObjectiveCard.Tone.NORMAL
	_card.show_objective(_tracker.eyebrow, _tracker.text, _tracker.ratio, "", _tracker.timer, tone)


func _on_announced(text_key: String) -> void:
	if _card != null:
		_card.flash(tr(text_key), Settings.reduced_effects)


func _process(delta: float) -> void:
	if _card != null:
		_card.tick(delta)


func _refresh_hint() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var index: int = -1 if sim.tutorial == null else sim.tutorial.step
	if index == _hint_step:
		return
	_hint_step = index
	if index >= 0 and index < SideTutorial.Step.COMPLETE:
		var command: String = _binding(SideTutorial.ACTIONS[index])
		var down: String = _binding(&"p1_evade")
		var guard: String = _binding(&"p1_block")
		_hint.text = tr(SideTutorial.INSTRUCTIONS[index]).format({"key": command, "down": down, "block": guard})
	else:
		_hint.text = "%s  %s" % [_binding(&"p1_pause"), tr("HINT_PAUSE")]


func _binding(action: StringName) -> String:
	if InputDevice.current == InputDevice.Device.PAD:
		var names: PackedStringArray = ControlHints.button_names(action)
		if not names.is_empty():
			return names[0]
	return ControlHints.key_label(action)


func _on_device_changed(_device: int) -> void:
	_hint_step = -2
	_refresh_hint()


func _touch_condition(id: StringName) -> bool:
	return id == &"fourth_power" and sim.player.powers[FighterState.FOURTH_SLOT] != null


func touch_back_visible() -> bool:
	return false


func screen_music() -> MusicData:
	if sim == null:
		return null
	return level_music(mode.data, null if sim.sections.is_empty() else sim.current_section())


static func level_music(level: SideLevelData, section: SideSectionData) -> MusicData:
	if section != null and section.music != null:
		return section.music
	return level.music if level.music != null else level.arena.music


func screen_ambience() -> AudioStream:
	return mode.data.arena.ambience if mode != null else null


func music_unpaused() -> bool:
	return _result_open


func music_cue() -> int:
	return cue_of(sim.boss_engaged, null if sim.sections.is_empty() else sim.current_section())


static func focus_index(target_index: int, boss_index: int) -> int:
	return target_index if target_index > 0 and target_index == boss_index else -1


static func cue_of(boss_engaged: bool, section: SideSectionData) -> int:
	if boss_engaged:
		return SideSectionData.MusicCue.BOSS
	return section.music_cue if section != null else SideSectionData.MusicCue.TRAVERSAL


func _update_music() -> void:
	if _audio == null or _result_open:
		return
	var cue: int = music_cue()
	var target: FighterState = sim.target_of(sim.player)
	_audio.focus_target = focus_index(target.index if target != null else -1, sim.boss_index())
	_audio.intensity_floor = MIX.side_cue_floors[cue]
	var boss: bool = cue == SideSectionData.MusicCue.BOSS
	if boss and not _boss_music:
		AudioDirector.play_sting(MIX.boss_sting)
	_boss_music = boss
	_audio.climax = boss
	AudioDirector.play_music(screen_music())


func _play_vignette() -> void:
	if mode.external:
		return
	AudioDirector.set_combat_music(false)
	AudioDirector.set_music_climax(false)
	AudioDirector.play_music(ROUTES.results[&"victory" if mode.result.won else &"defeat"] as MusicData)
	AudioDirector.set_music_intensity(MIX.result_intensity)


func _exit_tree() -> void:
	AudioDirector.stop_music()
	AudioDirector.stop_ambience()
	if InputDevice.device_changed.is_connected(_on_device_changed):
		InputDevice.device_changed.disconnect(_on_device_changed)


func _unhandled_input(event: InputEvent) -> void:
	if sim == null or event.is_echo():
		return
	if event.is_action_pressed(&"debug_overlay"):
		_debug.visible = not _debug.visible
		_debug_label.visible = _debug.visible
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"p1_pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		SceneRouter.push(&"side_overlay", {"mode": mode})
