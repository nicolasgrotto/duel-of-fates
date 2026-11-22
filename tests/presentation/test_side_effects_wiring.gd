extends TestCase

const SIDE_SCREEN = preload("res://screens/side/side_screen.gd")
const EFFECTS: EffectsConfig = preload("res://data/balance/effects_config.tres")
const POWER_VFX: PowerVfxConfig = preload("res://data/balance/power_vfx_config.tres")
const FORGE: SideLevelData = preload("res://data/side/levels/forge_passage.tres")
const CONDUITS: SideLevelData = preload("res://data/side/levels/proving_ground.tres")
const HERON: CharacterData = preload("res://data/characters/heron/heron.tres")
const CROWD: int = 8


class Layers:
	var sim: SideSimulation
	var root: Node2D
	var runner: SideTickRunner
	var views: Array[FighterView] = []
	var consumers: Array[FighterView] = []
	var debris: DebrisLayer = DebrisLayer.new()
	var powers: SidePowerView = SidePowerView.new()
	var hits: EffectsDirector = EffectsDirector.new()
	var camera: SideCamera = SideCamera.new()
	var screen: ScreenEffects = ScreenEffects.new()
	var rumble: DuelRumble = DuelRumble.new()
	var audio: DuelAudio = DuelAudio.new()


func _layers(level: SideLevelData) -> Layers:
	var layers: Layers = Layers.new()
	layers.sim = SideMode.new(level, HERON, SideLoadout.new(), true).create_simulation()
	layers.root = Node2D.new()
	layers.runner = SideTickRunner.new()
	layers.runner.sim = layers.sim
	layers.root.add_child(layers.runner)
	var glow: Node2D = Node2D.new()
	layers.root.add_child(glow)
	for index in layers.sim.actor_count:
		var actor: FighterState = layers.sim.fighters[index]
		var view: SideFighterView = SideFighterView.new()
		layers.root.add_child(view)
		view.setup(actor, layers.sim.opponent_of(actor), layers.runner, EFFECTS, glow, actor.character.costumes[0], false)
		view.position = Vector2(actor.x, -actor.y)
		layers.views.append(view)
	layers.debris.config = POWER_VFX
	layers.powers.vfx = POWER_VFX
	layers.powers.attach(layers.sim)
	layers.hits.config = EFFECTS
	layers.hits.sim = layers.sim
	for node in [layers.debris, layers.powers, layers.hits, layers.camera, layers.screen, layers.rumble, layers.audio]:
		layers.root.add_child(node)
	layers.consumers = SIDE_SCREEN.link_layers(layers.sim, layers.runner, layers.views, layers.debris, layers.powers, layers.hits, layers.camera, layers.screen, layers.rumble, layers.audio)
	layers.audio.sim = layers.sim
	layers.audio.resize_fighters(layers.sim.actor_count)
	return layers


func _crowded_level() -> SideLevelData:
	var level: SideLevelData = FORGE.duplicate(true) as SideLevelData
	var pool: Array[SideEnemyData] = []
	for enemy in FORGE.enemies:
		if enemy.tactic != SideEnemyData.Tactic.BOSS:
			pool.append(enemy)
	level.enemies.clear()
	level.boss_section = Rect2()
	level.sections.clear()
	level.devices.clear()
	for index in CROWD - 1:
		var enemy: SideEnemyData = pool[index % pool.size()].duplicate() as SideEnemyData
		enemy.spawn = Vector2(FORGE.start_position.x + 150.0 + 90.0 * index, 0.0)
		enemy.section = 0
		enemy.wave = 0
		level.enemies.append(enemy)
	return level


func test_layers_and_signals_are_linked_for_every_actor() -> void:
	var layers: Layers = _layers(FORGE)
	assert_true(layers.debris.sim == layers.sim)
	assert_true(layers.debris.arena == FORGE.arena)
	assert_true(layers.runner.combat_event.is_connected(layers.debris.on_event))
	assert_true(layers.runner.combat_event.is_connected(layers.powers.on_event))
	assert_true(layers.runner.combat_event.is_connected(layers.hits.on_event))
	assert_true(layers.runner.ticked.is_connected(layers.audio.on_ticked))
	assert_true(layers.hits.camera_impulse.is_connected(layers.camera.impulse))
	assert_true(layers.hits.screen_flash.is_connected(layers.screen.flash))
	assert_true(layers.hits.rumbled.is_connected(layers.rumble.on_rumbled))
	var fighters: int = layers.sim.fighters.size()
	assert_eq(fighters, layers.sim.actor_count + 1)
	for consumer in [layers.debris.views, layers.hits.views, layers.powers.views, layers.audio.views]:
		assert_eq(consumer.size(), fighters, "views cover the inactive dummy")
		assert_true(consumer[fighters - 1] == layers.views[0], "the inactive dummy uses the protagonist view everywhere")
	layers.root.free()


func test_voice_limit_keeps_the_nearest_actors_with_eight_actors() -> void:
	var layers: Layers = _layers(_crowded_level())
	assert_eq(layers.sim.actor_count, CROWD)
	layers.audio._process(1.0 / 60.0)
	assert_eq(layers.audio.audible_voices(), DuelAudio.MAX_FIGHTER_VOICES)
	assert_eq(layers.audio._audible[0], 1, "the protagonist is always heard")
	assert_eq(layers.audio._audible[CROWD - 1], 0, "the farthest enemy is silent")
	layers.root.free()
	var duel: Layers = _layers(CONDUITS)
	duel.audio._process(1.0 / 60.0)
	assert_eq(duel.audio.audible_voices(), duel.sim.actor_count, "four or fewer actors are all heard")
	duel.root.free()


func test_camera_impulse_shakes_punches_and_settles() -> void:
	var camera: SideCamera = SideCamera.new()
	camera.config = EFFECTS
	camera.base_zoom = 2.0
	camera.impulse(6.0, 0.2, 0.05, Vector2.ZERO)
	camera._apply_impulse(1.0 / 60.0)
	assert_gt(camera.zoom.x, 2.0)
	assert_gt(camera.offset.length(), 0.0)
	for i in 60:
		camera._apply_impulse(1.0 / 60.0)
	assert_eq(camera.offset, Vector2.ZERO)
	assert_almost(camera.zoom.x, 2.0)
	camera.free()


func test_camera_frames_the_boss_section_of_a_long_level() -> void:
	var sim: SideSimulation = SideMode.new(FORGE, HERON, SideLoadout.new(), true).create_simulation()
	var last: int = sim.sections.size() - 1
	for index in last:
		sim.section_done[index] = 1
	for index in range(2, sim.actor_count):
		sim.kill(sim.fighters[index], sim.player, null)
	var neutral: Intent = Intent.new()
	sim._place(sim.player, Vector2(FORGE.enemies[0].spawn.x - 55.0, 0.0), 1)
	sim.step(neutral, neutral)
	sim.step(neutral, neutral)
	assert_true(sim.boss_engaged)
	var focus: Vector2 = SideCamera.boss_focus(sim)
	assert_almost(focus.x, sim.sections[last].arena.get_center().x)
	assert_almost(focus.y, sim.settings.camera_lift)
