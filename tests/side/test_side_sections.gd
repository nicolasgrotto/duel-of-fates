extends TestCase

const CONFIG: CombatConfig = preload("res://data/balance/combat_config.tres")
const HERON: CharacterData = preload("res://data/characters/heron/heron.tres")
const GUARDIAN: CharacterData = preload("res://data/characters/guardian/guardian.tres")
const BASTION: CharacterData = preload("res://data/characters/bastion/bastion.tres")
const SECTION = preload("res://data/side/side_section_data.gd")
const OBJECTIVE = preload("res://data/side/side_objective_data.gd")
const DEVICE = preload("res://data/side/side_device_data.gd")
const LEVEL_FOLDER: String = "res://data/side/levels/"
const RUN_TICKS: int = 5400


func _enemy(character: CharacterData, section: int, x: float, wave: int = 0) -> SideEnemyData:
	var enemy: SideEnemyData = SideEnemyData.new()
	enemy.character = character
	enemy.section = section
	enemy.wave = wave
	enemy.health_ratio = 0.05
	enemy.spawn = Vector2(x, 0.0)
	return enemy


func _section(start_x: float, kind: int = -1, area: Rect2 = Rect2(), seconds: float = 0.0) -> Resource:
	var section: Resource = SECTION.new()
	section.start_x = start_x
	if kind >= 0:
		var objective: Resource = OBJECTIVE.new()
		objective.kind = kind
		objective.area = area
		objective.seconds = seconds
		section.objective = objective
	return section


func _device(kind: int, section: int, rect: Rect2, opens: PackedInt32Array = PackedInt32Array()) -> Resource:
	var device: Resource = DEVICE.new()
	device.kind = kind
	device.section = section
	device.rect = rect
	device.opens = opens
	device.health = 30.0
	return device


func _stage() -> SideLevelData:
	var level: SideLevelData = SideLevelData.new()
	level.world_bounds = Rect2(-1000.0, -200.0, 4000.0, 800.0)
	level.platforms = [Rect2(-1000.0, -40.0, 4000.0, 40.0)]
	level.start_position = Vector2(-900.0, 0.0)
	level.exit_area = Rect2(2900.0, -10.0, 80.0, 90.0)
	level.needs_clear = false
	level.enemies = [_enemy(GUARDIAN, 0, -500.0), _enemy(GUARDIAN, 1, 600.0), _enemy(BASTION, 1, 700.0), _enemy(GUARDIAN, 2, 1800.0, 1)]
	level.sections = [_section(-1.0e9), _section(400.0, OBJECTIVE.Kind.INTERACT), _section(1500.0, OBJECTIVE.Kind.HOLD, Rect2(1500.0, -10.0, 300.0, 200.0), 1.0)]
	level.sections[2].objective.wave_seconds = PackedFloat32Array([0.5])
	level.devices = [_device(DEVICE.Kind.LEVER, 1, Rect2(520.0, 0.0, 30.0, 80.0), PackedInt32Array([1])), _device(DEVICE.Kind.DOOR, 1, Rect2(1450.0, 0.0, 30.0, 200.0))]
	return level


func _sim(level: SideLevelData) -> SideSimulation:
	return SideSimulation.new(CONFIG, level, HERON)


func _idle(sim: SideSimulation, ticks: int) -> void:
	var intents: Array[Intent] = []
	for index in sim.actor_count:
		intents.append(Intent.new())
	for tick in ticks:
		sim.advance(intents)


func _teleport(sim: SideSimulation, x: float) -> void:
	sim.player.x = x
	sim.player.vx = 0.0


func test_slots_are_reused_across_sections_by_matching_key() -> void:
	var level: SideLevelData = _stage()
	var plan: PackedInt32Array = SideSimulation.slot_plan(level)
	assert_eq(plan, PackedInt32Array([1, 1, 2, 1]), "the three guardians of different sections share one slot")
	var sim: SideSimulation = _sim(level)
	assert_eq(sim.actor_count, 3)
	assert_eq(sim.slot_enemy[1], 0)
	assert_false(sim.combatant_active(2), "section 1 enemies wait")


func test_sections_activate_in_order_and_interact_opens_the_door() -> void:
	var sim: SideSimulation = _sim(_stage())
	_teleport(sim, 450.0)
	_idle(sim, 1)
	assert_eq(sim.section, 1)
	assert_eq(sim.slot_enemy[1], 1, "slot 1 now holds the section 1 guardian")
	assert_true(sim.combatant_active(2))
	_teleport(sim, 1600.0)
	_idle(sim, 1)
	assert_eq(sim.section, 1, "interact gates the next section")
	assert_true(sim.movement_bounds(sim.player).end.x <= 1500.0)
	sim._switch_device(0)
	assert_eq(sim.device_on[1], 1, "the lever opens the door")
	_idle(sim, 1)
	assert_eq(sim.section_done[1], 1)


func test_hold_spawns_its_wave_and_completes() -> void:
	var sim: SideSimulation = _sim(_stage())
	sim.section_done[1] = 1
	_teleport(sim, 1600.0)
	_idle(sim, 2)
	assert_eq(sim.section, 2)
	assert_eq(sim.enemy_spawned[3], 0)
	_teleport(sim, 1600.0)
	_idle(sim, Ticks.from_seconds(0.5) + 1)
	assert_eq(sim.enemy_spawned[3], 1, "the wave arrives on time")
	_teleport(sim, 1600.0)
	_idle(sim, Ticks.from_seconds(0.6))
	assert_eq(sim.section_done[2], 1)


func test_escape_fails_when_time_runs_out() -> void:
	var level: SideLevelData = _stage()
	level.sections[0].objective = OBJECTIVE.new()
	level.sections[0].objective.kind = OBJECTIVE.Kind.ESCAPE
	level.sections[0].objective.seconds = 0.2
	level.sections[0].objective.area = Rect2(300.0, -10.0, 50.0, 200.0)
	var sim: SideSimulation = _sim(level)
	_idle(sim, Ticks.from_seconds(0.3))
	assert_true(sim.completed)
	assert_false(sim.won)
	assert_true(sim.objective_failed)


func test_snapshot_restores_sections_devices_and_objectives() -> void:
	var sim: SideSimulation = _sim(_stage())
	_teleport(sim, 450.0)
	_idle(sim, 3)
	sim._switch_device(0)
	var snapshot: Dictionary = sim.capture()
	var resumed: SideSimulation = _sim(_stage())
	resumed.restore(snapshot)
	assert_eq(resumed.section, 1)
	assert_eq(resumed.device_on, sim.device_on)
	assert_eq(resumed.slot_enemy, sim.slot_enemy)
	assert_eq(resumed.solids.size(), sim.solids.size(), "the opened door stays open")
	_idle(sim, 120)
	_idle(resumed, 120)
	assert_eq(resumed.player.x, sim.player.x)
	assert_eq(resumed.capture().hash(), sim.capture().hash(), "same state after the same ticks")


func test_rect_index_returns_the_same_rects_as_a_full_scan() -> void:
	var rects: Array[Rect2] = []
	for index in 40:
		rects.append(Rect2(-1000.0 + 97.0 * index, float(index % 5) * 30.0, 60.0 + float(index % 3) * 150.0, 20.0))
	var index_map: RefCounted = SideSimulation.RectIndex.new()
	index_map.build(rects, Rect2(-1000.0, -200.0, 4400.0, 800.0), 256.0)
	for probe in 30:
		var from_x: float = -1100.0 + 150.0 * probe
		var to_x: float = from_x + 120.0
		index_map.query(from_x, to_x)
		var found: Array[int] = []
		for hit in index_map.count:
			found.append(index_map.hits[hit])
		for rect_index in rects.size():
			var rect: Rect2 = rects[rect_index]
			if rect.end.x >= from_x and rect.position.x <= to_x:
				assert_true(found.has(rect_index), "probe %d misses rect %d" % [probe, rect_index])
		var sorted: Array[int] = found.duplicate()
		sorted.sort()
		assert_eq(found, sorted)


func test_levels_keep_event_headroom_with_the_route_pilot() -> void:
	for file in DirAccess.get_files_at(LEVEL_FOLDER):
		if not file.ends_with(".tres"):
			continue
		var level: SideLevelData = load(LEVEL_FOLDER + file)
		var sim: SideSimulation = SideMode.new(level, HERON, SideLoadout.new(), true).create_simulation()
		var pilot: SideRoutePilot = SideRoutePilot.new()
		var intents: Array[Intent] = []
		var controllers: Array[SideEnemyController] = []
		for index in sim.actor_count:
			intents.append(Intent.new())
		for index in range(1, sim.actor_count):
			controllers.append(SideEnemyController.new(sim.slot_data(index)))
		var busiest: int = 0
		for tick in RUN_TICKS:
			for index in controllers.size():
				if sim.slot_data(index + 1).tactic != SideEnemyData.Tactic.BOSS:
					controllers[index].produce(sim, index + 1, intents[index + 1])
			pilot.plan(sim, intents[0])
			sim.advance(intents)
			var active: int = 0
			for projectile in sim.projectiles:
				active += int(projectile.active)
			busiest = maxi(busiest, active)
			if sim.completed:
				break
		assert_eq(sim.event_overflows, 0, file)
		assert_lt(float(busiest), float(sim.settings.projectile_capacity) * 0.5, file)


func test_resumed_attempts_do_not_set_a_best_time() -> void:
	var progress: SideProgress = SideProgress.new()
	progress.path = "user://test_side_sections_progress.cfg"
	if FileAccess.file_exists(progress.path):
		DirAccess.remove_absolute(progress.path)
	var result: SideResult = SideResult.new()
	result.level_id = &"side_test"
	result.won = true
	result.ticks = 300
	result.resumed = true
	progress.record(result)
	assert_eq(progress.best_time(&"side_test"), 0)
	result.resumed = false
	progress.record(result)
	assert_eq(progress.best_time(&"side_test"), 300)
	DirAccess.remove_absolute(progress.path)
