extends TestCase

const TEST_SAVE: String = "user://test_endless_expansion.cfg"
const HEAL_POWER: BlasterOpsPowerData = preload("res://data/blaster_ops/powers/heal.tres")


func _run(seed_value: int = 197) -> EndlessOpsRun:
	return EndlessOpsRun.new(seed_value)


func _node_of(run: EndlessOpsRun, kind: EndlessOpsRoom.Kind, step: int = -1) -> int:
	for index in run.nodes.size():
		var node: Dictionary = run.nodes[index]
		if EndlessOpsRun.CATALOG.rooms[node.room].kind == kind and (step < 0 or node.step == step):
			return index
	return -1


func _enter_directly(run: EndlessOpsRun, index: int) -> void:
	run.current = index
	run.phase = EndlessOpsRun.Phase.ROOM


func test_combat_and_elite_rooms_send_growing_waves_from_several_entries() -> void:
	var run: EndlessOpsRun = _run()
	for kind in [EndlessOpsRoom.Kind.COMBAT, EndlessOpsRoom.Kind.ELITE]:
		var index: int = _node_of(run, kind)
		assert_true(index >= 0)
		_enter_directly(run, index)
		var room: EndlessOpsRoom = run.room()
		var mission: BlasterOpsMissionData = EndlessOpsBuilder.mission_for(run)
		assert_eq(mission.waves.size(), room.waves, String(room.id))
		var stage: BlasterOpsStageData = mission.stages[-1]
		assert_eq(stage.first_wave, 0)
		assert_eq(stage.last_wave, room.waves - 1)
		assert_almost(stage.wave_gap_seconds, EndlessOpsRun.CATALOG.wave_gap_seconds)
		var expected: int = mini(room.wave_size + int(floor(run.nodes[index].step * room.wave_growth)), room.wave_cap)
		assert_eq(mission.waves[0].indices.size(), expected)
		assert_eq(mission.waves[-1].indices.size(), expected + 1)
		var entries: Dictionary = {}
		for placement in mission.map.enemies:
			entries[placement.position] = true
		assert_true(entries.size() >= 3, "enemies come from several entries")


func test_wave_size_grows_with_the_step_and_stops_at_the_cap() -> void:
	var run: EndlessOpsRun = _run()
	var room: EndlessOpsRoom = EndlessOpsRun.CATALOG.rooms[0]
	var chunk: EndlessOpsChunk = EndlessOpsRun.CATALOG.chunks[0]
	var sizes: Array[int] = []
	for step in [1, 5]:
		var index: int = step * EndlessOpsRun.CATALOG.columns
		run.nodes[index].room = 0
		_enter_directly(run, index)
		sizes.append(EndlessOpsBuilder.wave_plan(run, room, chunk)[0].size())
	assert_true(sizes[1] >= sizes[0])
	assert_true(sizes[1] <= room.wave_cap)


func test_every_shape_keeps_the_room_connected() -> void:
	var changed: int = 0
	for chunk in EndlessOpsRun.CATALOG.chunks:
		var open: BlasterOpsArenaData = EndlessOpsBuilder.map_for(chunk, PackedInt32Array())
		for shape in EndlessOpsRun.Shape.size():
			var map: BlasterOpsArenaData = EndlessOpsBuilder.map_for(chunk, PackedInt32Array(), shape)
			if map.rows != open.rows:
				changed += 1
			var navigation: InfiltrationNavigation = InfiltrationNavigation.new(map)
			for point in [Vector2(chunk.exit), Vector2(chunk.terminal)] + Array(chunk.spawns):
				assert_false(map.is_solid(int(point.x), int(point.y)), "%s shape %d" % [chunk.id, shape])
				assert_ne(navigation.path_tiles(map.player_spawn, (point + Vector2.ONE * 0.5) * map.tile_size), InfiltrationNavigation.NONE, "%s shape %d" % [chunk.id, shape])
	assert_true(changed >= EndlessOpsRun.CATALOG.chunks.size() * 2, "shapes change most rooms")


func test_seed_picks_the_same_boss_and_shapes() -> void:
	var picked: Dictionary = {}
	for seed_value in range(30):
		var a: EndlessOpsRun = _run(seed_value)
		var b: EndlessOpsRun = _run(seed_value)
		assert_eq(a.boss, b.boss)
		assert_eq(a.nodes, b.nodes)
		picked[a.boss] = true
	assert_eq(picked.size(), EndlessOpsRun.CATALOG.bosses.size(), "every boss appears")


func test_boss_room_uses_the_unique_boss_with_movement_and_reinforcements() -> void:
	for boss_index in EndlessOpsRun.CATALOG.bosses.size():
		var run: EndlessOpsRun = _run()
		run.boss = boss_index
		_enter_directly(run, _node_of(run, EndlessOpsRoom.Kind.BOSS))
		var boss: EndlessOpsBoss = run.boss_data()
		var mission: BlasterOpsMissionData = EndlessOpsBuilder.mission_for(run)
		assert_eq(mission.phases.size(), 3, String(boss.id))
		assert_eq(mission.map.enemies[0].enemy.id, boss.phases[0].enemy.id)
		var summoned: int = 0
		for index in mission.phases.size():
			var phase: BlasterOpsPhaseData = mission.phases[index]
			if index > 0 and not boss.phases[index].summons.is_empty():
				assert_true(phase.summon_wave > 0)
				assert_eq(mission.waves[phase.summon_wave].indices.size(), boss.phases[index].summons.size())
				summoned += 1
		assert_true(summoned > 0 or boss.phases[2].summons.size() > 0, String(boss.id))
		var moves: Dictionary = {}
		for phase in boss.phases:
			moves[phase.movement] = true
		assert_true(moves.size() >= 1)


func test_phase_change_releases_the_summon_wave() -> void:
	var run: EndlessOpsRun = _run()
	run.boss = 0
	_enter_directly(run, _node_of(run, EndlessOpsRoom.Kind.BOSS))
	var mode: EndlessOpsMode = EndlessOpsMode.new(run, TEST_SAVE)
	mode.routed = false
	var sim: BlasterOpsSimulation = mode.create_simulation()
	var progress: BlasterOpsMissionState = sim.mission as BlasterOpsMissionState
	var idle: InfiltrationIntent = InfiltrationIntent.new()
	var controller: BlasterOpsMissionController = BlasterOpsMissionController.new(sim.map, sim.targets.size())
	for tick in 120:
		sim.step(idle, controller.produce_all(sim))
	var target: InfiltrationActor = sim.targets[progress.definition.phase_target]
	assert_true(target.spawned)
	var summon: int = progress.definition.phases[1].summon_wave
	assert_true(summon > 0)
	target.health = progress.phase_health * 0.5
	sim.step(idle, controller.produce_all(sim))
	assert_eq(progress.phase_index, 1)
	assert_eq(progress.wave_index, summon)
	var arrived: bool = false
	for tick in 60:
		sim.step(idle, controller.produce_all(sim))
	for index in progress.definition.waves[summon].indices:
		arrived = arrived or sim.targets[index].spawned
	assert_true(arrived, "reinforcements enter on the phase change")


func test_charge_waits_aims_and_rushes() -> void:
	var run: EndlessOpsRun = _run()
	run.boss = 0
	_enter_directly(run, _node_of(run, EndlessOpsRoom.Kind.BOSS))
	var mode: EndlessOpsMode = EndlessOpsMode.new(run, TEST_SAVE)
	mode.routed = false
	var sim: BlasterOpsSimulation = mode.create_simulation()
	var progress: BlasterOpsMissionState = sim.mission as BlasterOpsMissionState
	var controller: BlasterOpsMissionController = BlasterOpsMissionController.new(sim.map, sim.targets.size())
	var phase: BlasterOpsPhaseData = progress.definition.phases[0]
	assert_eq(phase.movement, BlasterOpsPhaseData.Movement.CHARGE)
	var idle: InfiltrationIntent = InfiltrationIntent.new()
	while not sim.targets[progress.definition.phase_target].spawned:
		sim.step(idle, controller.produce_all(sim))
	var cycle: int = Ticks.from_seconds(phase.charge_interval)
	var telegraph: int = Ticks.from_seconds(phase.charge_telegraph)
	var rush: int = Ticks.from_seconds(phase.charge_seconds)
	var still: int = 0
	var fast: int = 0
	for tick in cycle:
		var moment: int = sim.tick % cycle
		var movement: Vector2 = controller.produce_all(sim)[progress.definition.phase_target].movement
		if moment >= cycle - telegraph - rush and moment < cycle - rush:
			still += 1 if movement == Vector2.ZERO else 0
		elif moment >= cycle - rush:
			fast += 1 if movement.length() > 0.99 else 0
		sim.step(idle, controller.produce_all(sim))
	assert_eq(still, telegraph, "stands still while aiming")
	assert_eq(fast, rush, "rushes at full speed")


func test_event_room_offers_choices_and_recruits_an_ally() -> void:
	var run: EndlessOpsRun = _run()
	_enter_directly(run, _node_of(run, EndlessOpsRoom.Kind.EVENT))
	run._offer_events()
	assert_eq(run.event_offers.size(), EndlessOpsRun.CATALOG.event_offer_count)
	assert_ne(run.event_offers[0], run.event_offers[1])
	run.phase = EndlessOpsRun.Phase.EVENT
	var recruit: int = -1
	for index in EndlessOpsRun.CATALOG.events.size():
		if EndlessOpsRun.CATALOG.events[index].kind == EndlessOpsEvent.Kind.RECRUIT:
			recruit = index
	run.event_offers = PackedInt32Array([recruit])
	run.visited.append(run.current)
	assert_true(run.choose_event(recruit))
	assert_eq(run.phase, EndlessOpsRun.Phase.UPGRADE)
	assert_eq(run.allies.size(), 1)
	run.phase = EndlessOpsRun.Phase.ROUTE
	_enter_directly(run, _node_of(run, EndlessOpsRoom.Kind.COMBAT))
	var mission: BlasterOpsMissionData = EndlessOpsBuilder.mission_for(run)
	assert_eq(mission.prisoner_spawns.size(), 1)
	assert_eq(mission.ally_roles[0].id, run.allies[0])
	assert_eq(mission.required_prisoners(), 0)
	assert_true(mission.prisoners_join, "hired allies start at the player's side")
	assert_eq(InfiltrationMissionState.new(mission).recruited[0], 1)


func test_power_and_pact_events_change_the_run() -> void:
	var run: EndlessOpsRun = _run()
	_enter_directly(run, _node_of(run, EndlessOpsRoom.Kind.EVENT))
	var events: Array[EndlessOpsEvent] = EndlessOpsRun.CATALOG.events
	for index in events.size():
		if events[index].kind == EndlessOpsEvent.Kind.POWER:
			var choice: Dictionary = run.event_choice(index)
			assert_eq(run.event_available(index), choice.has("power") and run.free_power_slots() > 0)
			if choice.has("power") and run.free_power_slots() > 0:
				run._apply_choice(choice)
				var loadout: BlasterOpsLoadout = EndlessOpsBuilder.equipment(run)
				var found: bool = false
				for slot in loadout.slot_count():
					found = found or loadout.slot(slot).power.id == choice.power
				assert_true(found, "the extra power is equipped")
		if events[index].kind == EndlessOpsEvent.Kind.BLOOD_PACT:
			var before: float = run.health
			var levels: int = 0
			for level in run.levels:
				levels += level
			run._apply_choice({"event": index})
			assert_almost(run.health, maxf(before - events[index].amount, 1.0))
			var after: int = 0
			for level in run.levels:
				after += level
			assert_eq(after, levels + events[index].levels)


func test_allies_and_powers_survive_the_checkpoint() -> void:
	EndlessOpsCheckpoint.consume(TEST_SAVE)
	var run: EndlessOpsRun = _run()
	run.allies = [&"medic"]
	run.powers = [&"freeze"]
	assert_eq(EndlessOpsCheckpoint.save_run(run, TEST_SAVE), OK)
	var loaded: EndlessOpsRun = EndlessOpsCheckpoint.load_run(TEST_SAVE)
	assert_eq(loaded.allies, run.allies)
	assert_eq(loaded.powers, run.powers)
	assert_eq(loaded.checkpoint(), run.checkpoint())
	EndlessOpsCheckpoint.consume(TEST_SAVE)


func test_heal_is_weaker_only_inside_the_run() -> void:
	var loadout: BlasterOpsLoadout = BlasterOpsLoadout.new()
	loadout.power = HEAL_POWER
	EndlessOpsBuilder._weaken_heal(loadout)
	assert_almost(loadout.power.effect_scale, HEAL_POWER.effect_scale * EndlessOpsRun.CATALOG.heal_effect_scale)
	assert_almost(loadout.power.cooldown, HEAL_POWER.cooldown * EndlessOpsRun.CATALOG.heal_cooldown_scale)
	assert_almost(HEAL_POWER.effect_scale, 2.0)
	assert_almost(EndlessOpsRun.CATALOG.rooms[2].heal, 25.0)
