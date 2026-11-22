extends TestCase

const EFFECTS: EffectsConfig = preload("res://data/balance/effects_config.tres")
const POWER_VFX: PowerVfxConfig = preload("res://data/balance/power_vfx_config.tres")
const HERON: CharacterData = preload("res://data/characters/heron/heron.tres")
const LEVEL_FOLDER: String = "res://data/side/levels/"
const TICKS: int = 600
const DUEL_FIGHTERS: int = 2


class Stage:
	var sim: SideSimulation
	var root: Node2D
	var runner: SideTickRunner
	var views: Array[FighterView] = []
	var debris: DebrisLayer
	var powers: SidePowerView
	var hits: EffectsDirector
	var audio: DuelAudio


func _levels() -> Array[SideLevelData]:
	var levels: Array[SideLevelData] = []
	for file in DirAccess.get_files_at(LEVEL_FOLDER):
		if file.ends_with(".tres"):
			levels.append(load(LEVEL_FOLDER + file) as SideLevelData)
	return levels


func _stage(level: SideLevelData) -> Stage:
	var stage: Stage = Stage.new()
	stage.sim = SideMode.new(level, HERON, SideLoadout.new(), true).create_simulation()
	stage.root = Node2D.new()
	Engine.get_main_loop().root.add_child(stage.root)
	stage.runner = SideTickRunner.new()
	stage.runner.sim = stage.sim
	stage.root.add_child(stage.runner)
	var glow: Node2D = Node2D.new()
	stage.root.add_child(glow)
	var colors: Array[Color] = []
	for index in stage.sim.actor_count:
		var actor: FighterState = stage.sim.fighters[index]
		var view: SideFighterView = SideFighterView.new()
		stage.root.add_child(view)
		view.setup(actor, stage.sim.opponent_of(actor), stage.runner, EFFECTS, glow, actor.character.costumes[0], false)
		stage.views.append(view)
		colors.append(view.blade.color)
	stage.debris = DebrisLayer.new()
	stage.debris.config = POWER_VFX
	stage.root.add_child(stage.debris)
	stage.debris._ready()
	stage.powers = SidePowerView.new()
	stage.powers.vfx = POWER_VFX
	stage.powers.debris = stage.debris
	stage.powers.attach(stage.sim)
	stage.powers.views.assign(stage.views)
	stage.powers.views.append(stage.views[0])
	stage.powers.blade_colors.assign(colors)
	stage.powers.blade_colors.append(colors[0])
	glow.add_child(stage.powers)
	stage.powers._ready()
	stage.hits = EffectsDirector.new()
	stage.hits.config = EFFECTS
	stage.hits.sim = stage.sim
	stage.hits.views.assign(stage.views)
	stage.hits.blade_colors.assign(colors)
	glow.add_child(stage.hits)
	stage.hits._ready()
	stage.audio = DuelAudio.new()
	stage.root.add_child(stage.audio)
	stage.audio.sim = stage.sim
	stage.audio.views = stage.views
	stage.audio.resize_fighters(stage.views.size())
	return stage


func _free(stage: Stage) -> void:
	stage.root.free()


func _play(stage: Stage) -> void:
	var level: SideLevelData = stage.sim.level
	var pilot: SideRoutePilot = SideRoutePilot.new()
	var enemies: Array[SideEnemyController] = []
	for index in range(1, stage.sim.actor_count):
		enemies.append(SideEnemyController.new(stage.sim.slot_data(index)))
	var intents: Array[Intent] = []
	for index in stage.sim.actor_count:
		intents.append(Intent.new())
	var delta: float = 1.0 / 60.0
	for tick in TICKS:
		for index in enemies.size():
			if stage.sim.slot_data(index + 1).tactic != SideEnemyData.Tactic.BOSS:
				enemies[index].produce(stage.sim, index + 1, intents[index + 1])
		pilot.plan(stage.sim, intents[0])
		stage.sim.advance(intents)
		for i in stage.sim.event_count:
			var event: CombatEvent = stage.sim.events[i]
			stage.powers.on_event(event)
			stage.hits.on_event(event)
		stage.powers._process(delta)
		stage.debris._process(delta)
		stage.hits._process(delta)
		for fighter in stage.sim.fighters:
			stage.powers.shock_fade(fighter.index)
		if stage.sim.completed:
			break


func test_every_level_runs_the_presentation_with_all_actors() -> void:
	var levels: Array[SideLevelData] = _levels()
	assert_eq(levels.size(), 8, "tutorial, proving ground, the five levels and the Saga rooftops")
	for level in levels:
		var stage: Stage = _stage(level)
		assert_gt(float(stage.sim.fighters.size()), float(DUEL_FIGHTERS), String(level.id))
		_play(stage)
		_free(stage)


static func _per_fighter_sizes(node: Object) -> Dictionary:
	var sizes: Dictionary = {}
	for property in node.get_script().get_script_property_list():
		var value: Variant = node.get(property.name)
		if value is Array or (typeof(value) >= TYPE_PACKED_BYTE_ARRAY and typeof(value) <= TYPE_PACKED_VECTOR4_ARRAY):
			var size: int = value.size()
			if size > 0 and size % DUEL_FIGHTERS == 0 and size <= DUEL_FIGHTERS * 2:
				sizes[property.name] = size / DUEL_FIGHTERS
	return sizes


func _assert_scaled(fresh: Dictionary, node: Object, count: int, label: String) -> void:
	assert_false(fresh.is_empty(), label)
	for property in fresh:
		var value: Variant = node.get(property)
		assert_eq(value.size(), fresh[property] * count, "%s.%s sized by the actors" % [label, property])


func test_every_per_fighter_array_follows_the_number_of_actors() -> void:
	var level: SideLevelData = load(LEVEL_FOLDER + "forge_passage.tres")
	var stage: Stage = _stage(level)
	var count: int = stage.sim.fighters.size()
	assert_gt(count, 3, "protagonist, several enemies and the inactive dummy")
	var fresh_powers: SidePowerView = SidePowerView.new()
	_assert_scaled(_per_fighter_sizes(fresh_powers), stage.powers, count, "PowerView")
	fresh_powers.free()
	var fresh_debris: DebrisLayer = DebrisLayer.new()
	var debris: DebrisLayer = DebrisLayer.new()
	debris.config = POWER_VFX
	debris.sim = stage.sim
	_assert_scaled(_per_fighter_sizes(fresh_debris), debris, count, "DebrisLayer")
	fresh_debris.free()
	debris.free()
	var fresh_audio: DuelAudio = DuelAudio.new()
	_assert_scaled(_per_fighter_sizes(fresh_audio), stage.audio, stage.views.size(), "DuelAudio")
	fresh_audio.free()
	for players in [stage.audio._hums, stage.audio._detuned_hums, stage.audio._channels]:
		assert_eq(players.size(), stage.views.size())
	_free(stage)
