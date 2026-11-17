extends Node2D

const COMBAT: CombatConfig = preload("res://data/balance/combat_config.tres")
const EFFECTS: EffectsConfig = preload("res://data/balance/effects_config.tres")
const POWER_VFX: PowerVfxConfig = preload("res://data/balance/power_vfx_config.tres")
const PALETTE: UiPalette = preload("res://ui/palette.tres")
const THEME: Theme = preload("res://ui/theme/main_theme.tres")
const PRACTICE: SideLevelData = preload("res://data/side/levels/proving_ground.tres")
const DEFAULT_CHARACTER: CharacterData = preload("res://data/characters/heron/heron.tres")
const TOUCH_LAYOUT: TouchLayoutData = preload("res://data/touch/duel.tres")

var sim: SideSimulation
var runner: SideTickRunner
var _camera: SideCamera
var _views: Array[FighterView] = []
var _debug: SideDebug
var _debug_label: Label
var _hint: Label
var _objective: Label
var _bars: Array[HudBar] = []
var _params: Dictionary
var _result_open: bool = false
var _hint_step: int = -2


func _ready() -> void:
	_open_direct.call_deferred()


func _open_direct() -> void:
	if sim == null:
		open({})


func open(params: Dictionary) -> void:
	if sim != null:
		return
	_params = params
	var level: SideLevelData = params.get("level", PRACTICE)
	var character: CharacterData = params.get("character", DEFAULT_CHARACTER)
	sim = SideSimulation.new(COMBAT, level, character, params.get("seed", 1))
	var loadout: Array[PowerData] = []
	loadout.assign(params.get("powers", []))
	if not loadout.is_empty():
		sim.player.equip_powers(loadout)
	var flow_level: int = params.get("flow_level", 0)
	if flow_level > 0:
		sim.player.set_flow_level(flow_level, sim.config)
	runner = SideTickRunner.new()
	var controllers: Array[FighterController] = [PlayerController.new(0)]
	for enemy in level.enemies:
		controllers.append(SideEnemyController.new(enemy))
	runner.begin(sim, controllers)
	add_child(runner)
	_build_world()
	_build_hud()
	if DisplayServer.get_name() != "headless":
		TouchLayer.show_layout(TOUCH_LAYOUT, _touch_condition)
		InputDevice.device_changed.connect(_on_device_changed)
	runner.ticked.connect(_on_tick)
	_refresh()
	AudioDirector.play_music(level.arena.music)
	AudioDirector.play_ambience(level.arena.ambience)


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
	var terrain: SideTerrain = SideTerrain.new()
	terrain.level = sim.level
	world.add_child(terrain)
	var glow: CanvasLayer = CanvasLayer.new()
	glow.layer = 2
	glow.follow_viewport_enabled = true
	stage.viewport.add_child(glow)
	_camera = SideCamera.new()
	_camera.zoom = Vector2.ONE * get_viewport_rect().size.y / (EFFECTS.units_per_pixel * EFFECTS.neutral_grid_height)
	add_child(_camera)
	_camera.make_current()
	_camera.start(sim)
	stage.rig = _camera
	_build_fighters(world, glow)
	_build_effects(world, glow, ambient)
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
		view.show_finishers = false
		view.reduced_effects = Settings.reduced_effects
		world.add_child(view)
		var costume: CostumeData = _params.get("costume", actor.character.costumes[0]) if index == 0 else actor.character.costumes[0]
		view.setup(actor, sim.opponent_of(actor), runner, EFFECTS, glow, costume, false)
		if index == 0 and _params.has("blade_color"):
			view.set_blade_color(_params["blade_color"])
		runner.combat_event.connect(view.on_event)
		_views.append(view)
	_update_views()


func _build_effects(world: Node2D, glow: CanvasLayer, ambient: CanvasModulate) -> void:
	var colors: Array[Color] = []
	for view in _views:
		colors.append(view.blade.color)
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
	powers.views.assign(_views)
	powers.views.append(_views[0])
	powers.blade_colors.assign(colors)
	powers.blade_colors.append(colors[0])
	glow.add_child(powers)
	runner.combat_event.connect(powers.on_event)
	var hits: EffectsDirector = EffectsDirector.new()
	hits.config = EFFECTS
	hits.sim = sim
	hits.reduced = Settings.reduced_effects
	hits.views.assign(_views)
	hits.blade_colors.assign(colors)
	hits.z_index = 20
	glow.add_child(hits)
	runner.combat_event.connect(hits.on_event)
	var audio: DuelAudio = DuelAudio.new()
	add_child(audio)
	audio.setup(sim, _views, 0)
	runner.combat_event.connect(_play_event.bind(audio))


func _play_event(event: CombatEvent, audio: DuelAudio) -> void:
	if event.type != CombatEvent.Type.DEATH:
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
	_objective = Label.new()
	_objective.theme_type_variation = &"HintLabel"
	_objective.text = tr(sim.level.title_key)
	panel.add_child(_objective)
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


func _on_tick() -> void:
	_update_views()
	_refresh()
	if sim.completed and not _result_open:
		_result_open = true
		SceneRouter.push(&"side_lab", {"attempt": _params, "result": sim.won})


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
	_refresh_hint()
	if _debug_label.visible:
		_debug_label.text = "%d FPS  tick %d  checkpoint %d  drops %d  falls %d" % [Engine.get_frames_per_second(), sim.tick, sim.checkpoint, sim.platform_drops, sim.pit_falls]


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
		_hint.text = tr(SideTutorial.INSTRUCTIONS[index]).format({"key": command, "down": down})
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


func _exit_tree() -> void:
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
		SceneRouter.push(&"side_lab", {"attempt": _params})
