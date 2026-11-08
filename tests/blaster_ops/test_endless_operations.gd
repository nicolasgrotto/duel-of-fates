extends TestCase

const TutorialSuite = preload("res://tests/blaster_ops/test_tutorials.gd")
const TEST_SAVE: String = "user://test_endless_checkpoint.cfg"
const ROOM_LIMIT: int = 60 * 300
const PILOT_DAMAGE_SCALE: float = 0.12


func _run(seed_value: int = 197, tutorial: bool = false) -> EndlessOpsRun:
	return EndlessOpsRun.new(seed_value, tutorial)


func _next(run: EndlessOpsRun, preferred: int = -1) -> int:
	for index in run.nodes.size():
		if run.reachable(index) and (preferred < 0 or int(run.nodes[index].room) == preferred):
			return index
	if preferred >= 0:
		return _next(run)
	return -1


func _mode(run: EndlessOpsRun) -> EndlessOpsMode:
	var mode: EndlessOpsMode = EndlessOpsMode.new(run, TEST_SAVE)
	mode.routed = false
	return mode


func _walk(run: EndlessOpsRun, observed: PackedStringArray, pilot_damage_scale: float = -1.0) -> BlasterOpsSimulation:
	var mode: EndlessOpsMode = _mode(run)
	var sim: BlasterOpsSimulation = mode.create_simulation()
	if pilot_damage_scale > 0.0:
		(sim.mission as BlasterOpsMissionState).definition.enemy_damage_scale = pilot_damage_scale
	var pilot: TutorialSuite.Pilot = TutorialSuite.Pilot.new(sim)
	var enemies: BlasterOpsMissionController = BlasterOpsMissionController.new(sim.map, sim.targets.size())
	var escorts: InfiltrationEscortController = InfiltrationEscortController.new(sim)
	var progress: BlasterOpsMissionState = sim.mission as BlasterOpsMissionState
	var previous: int = -1
	var defended_under_attack: bool = false
	for tick in ROOM_LIMIT:
		if progress.stage_index != previous:
			previous = progress.stage_index
			if progress.current_stage() != null:
				observed.append(progress.current_stage().title_key)
		if run.tutorial and progress.current_stage() != null and progress.current_stage().objective == BlasterOpsStageData.Objective.HOLD:
			for index in range(3, sim.targets.size()):
				defended_under_attack = defended_under_attack or (sim.targets[index].spawned and sim.targets[index].health > 0.0)
		sim.step(pilot.produce(sim), enemies.produce_all(sim), escorts.produce_all(sim))
		if progress.outcome != InfiltrationMissionState.Outcome.ACTIVE:
			break
	assert_eq(progress.outcome, InfiltrationMissionState.Outcome.COMPLETED, "room %d stage %d health %f" % [run.current, progress.stage_index, sim.player.health])
	assert_eq(progress.skip_report(), "")
	if run.tutorial and run.nodes[run.current].step == 4:
		assert_true(defended_under_attack, "hold wave must enter while defending")
	return sim


func test_seed_reproduces_route_chunks_rooms_offers_and_modifiers() -> void:
	for seed_value in range(25):
		var a: EndlessOpsRun = _run(seed_value)
		var b: EndlessOpsRun = _run(seed_value)
		assert_eq(a.nodes, b.nodes)
		assert_eq(a.modifiers, b.modifiers)
		assert_eq(a.modifiers.size(), 2)
		assert_ne(a.modifiers[0], a.modifiers[1])
		for step in EndlessOpsRun.CATALOG.steps - 1:
			var choice: int = _next(a)
			assert_true(a.enter(choice))
			assert_true(b.enter(choice))
			var ma: BlasterOpsMissionData = EndlessOpsBuilder.mission_for(a)
			var mb: BlasterOpsMissionData = EndlessOpsBuilder.mission_for(b)
			assert_eq(ma.map.rows, mb.map.rows)
			assert_eq(ma.map.player_spawn, mb.map.player_spawn)
			a.visited.append(choice)
			b.visited.append(choice)
			a.phase = EndlessOpsRun.Phase.UPGRADE
			b.phase = EndlessOpsRun.Phase.UPGRADE
			a._offer()
			b._offer()
			assert_eq(a.offers, b.offers)
			assert_eq(a.offers.size(), 3)
			assert_true(a.choose_upgrade(a.offers[0]))
			assert_true(b.choose_upgrade(b.offers[0]))
	assert_ne(_run(1).nodes, _run(2).nodes)


func test_same_seed_and_intents_replay_room_state() -> void:
	var a: EndlessOpsRun = _run()
	var b: EndlessOpsRun = _run()
	a.enter(_next(a))
	b.enter(_next(b))
	var sa: BlasterOpsSimulation = _mode(a).create_simulation()
	var sb: BlasterOpsSimulation = _mode(b).create_simulation()
	var ea: BlasterOpsMissionController = BlasterOpsMissionController.new(sa.map, sa.targets.size())
	var eb: BlasterOpsMissionController = BlasterOpsMissionController.new(sb.map, sb.targets.size())
	var command: InfiltrationIntent = InfiltrationIntent.new()
	for tick in 600:
		command.movement = Vector2.RIGHT if tick % 120 < 60 else Vector2.LEFT
		command.aim = Vector2.RIGHT
		command.held = Intent.Command.BLOCK
		sa.step(command, ea.produce_all(sa))
		sb.step(command, eb.produce_all(sb))
	assert_eq(sa.capture(), sb.capture())


func test_branching_only_allows_next_connected_column() -> void:
	var run: EndlessOpsRun = _run()
	assert_false(run.enter(3))
	assert_true(run.enter(0))
	assert_false(run.enter(1))
	run.visited.append(0)
	run.phase = EndlessOpsRun.Phase.ROUTE
	assert_true(run.reachable(3))
	assert_true(run.reachable(4))
	assert_false(run.reachable(5))
	assert_false(run.reachable(6))
	assert_false(run.reachable(-1))
	assert_false(run.reachable(999))


func test_every_upgrade_stacks_from_base_and_stops_at_cap() -> void:
	var run: EndlessOpsRun = _run()
	run.weapon_id = &"back_rifle"
	for index in run.levels.size():
		var upgrade: EndlessOpsUpgrade = EndlessOpsRun.CATALOG.upgrades[index]
		for level in upgrade.limit:
			assert_true(run._grant(index))
		assert_false(run._grant(index))
		assert_eq(run.levels[index], upgrade.limit)
	assert_false(run._grant(-1))
	assert_false(run._grant(100))
	var config: BlasterOpsConfig = EndlessOpsBuilder.configuration(run)
	assert_almost(config.heat_capacity, 160.0)
	assert_almost(config.health, 145.0)
	assert_almost(config.dodge_cooldown, BlasterOpsTraining.CONFIG.dodge_cooldown * 0.7)
	assert_almost(config.swing_damage, BlasterOpsTraining.CONFIG.swing_damage * EndlessOpsRun.CATALOG.blade_damage_scale * 1.45)
	assert_almost(config.cooling_rate, BlasterOpsTraining.CONFIG.cooling_rate * 1.6)
	assert_almost(config.duel_config.parry_window, BlasterOpsTraining.CONFIG.duel_config.parry_window + 0.09)
	assert_almost(BlasterOpsTraining.CONFIG.heat_capacity, 100.0)
	assert_almost(run.health, 145.0)
	assert_almost(EndlessOpsBuilder.configuration(run).swing_damage, config.swing_damage)


func test_offers_are_unique_exclude_capped_and_reject_unoffered_choice() -> void:
	var run: EndlessOpsRun = _run()
	run.enter(0)
	run.phase = EndlessOpsRun.Phase.UPGRADE
	run.levels[0] = EndlessOpsRun.CATALOG.upgrades[0].limit
	run._offer()
	assert_false(0 in run.offers)
	assert_eq(run.offers.size(), 3)
	assert_ne(run.offers[0], run.offers[1])
	assert_ne(run.offers[1], run.offers[2])
	assert_false(run.choose_upgrade(0))
	assert_true(run.choose_upgrade(run.offers[0]))
	assert_false(run.choose_upgrade(1))


func test_weapon_and_power_upgrades_use_local_copies() -> void:
	var run: EndlessOpsRun = _run()
	run.weapon_id = &"back_rifle"
	run._grant(0)
	run._grant(3)
	var base: BlasterOpsLoadout = BlasterOpsTraining.mission_loadout(CharacterRoster.character(&"guardian"), &"back_rifle")
	var cooldown: float = base.power.cooldown
	var equipment: BlasterOpsLoadout = EndlessOpsBuilder.equipment(run)
	assert_almost(equipment.fire_interval, base.fire_interval * 0.92)
	assert_almost(equipment.power.cooldown, cooldown * 0.9)
	assert_almost(base.power.cooldown, cooldown)
	assert_ne(equipment.power, base.power)
	assert_eq(equipment.blaster, base.blaster)


func test_handmade_chunks_have_connected_free_anchors_and_spawn_points() -> void:
	assert_eq(EndlessOpsRun.CATALOG.chunks.size(), 10)
	for chunk in EndlessOpsRun.CATALOG.chunks:
		var map: BlasterOpsArenaData = EndlessOpsBuilder.map_for(chunk, PackedInt32Array())
		var navigation: InfiltrationNavigation = InfiltrationNavigation.new(map)
		for point in [Vector2(chunk.exit), Vector2(chunk.terminal)] + Array(chunk.spawns):
			assert_false(map.is_solid(int(point.x), int(point.y)), String(chunk.id))
			assert_ne(navigation.path_tiles(map.player_spawn, (point + Vector2.ONE * 0.5) * map.tile_size), InfiltrationNavigation.NONE, String(chunk.id))


func test_modifiers_affect_local_covers_enemies_and_heat() -> void:
	var run: EndlessOpsRun = _run()
	run.modifiers = PackedInt32Array([0, 1, 2])
	run.enter(0)
	var mission: BlasterOpsMissionData = EndlessOpsBuilder.mission_for(run)
	assert_almost(mission.map.enemies[0].enemy.speed, run.room().enemies[0].speed * 1.15)
	var chunk: EndlessOpsChunk = EndlessOpsRun.CATALOG.chunks[run.nodes[0].chunk]
	var base: BlasterOpsArenaData = EndlessOpsBuilder.map_for(chunk, PackedInt32Array())
	for index in base.covers.size():
		assert_almost((mission.map as BlasterOpsArenaData).covers[index].health, base.covers[index].health * 0.5)
	var equipment: BlasterOpsLoadout = EndlessOpsBuilder.equipment(run)
	var original: BlasterOpsLoadout = BlasterOpsTraining.mission_loadout(CharacterRoster.character(run.character_id), run.weapon_id)
	assert_almost(equipment.heat_per_shot, original.heat_per_shot * 1.15)


func test_checkpoint_roundtrips_route_and_pending_offer_only_between_rooms() -> void:
	EndlessOpsCheckpoint.consume(TEST_SAVE)
	var run: EndlessOpsRun = _run()
	assert_eq(EndlessOpsCheckpoint.save_run(run, TEST_SAVE), OK)
	assert_eq(EndlessOpsCheckpoint.load_run(TEST_SAVE).checkpoint(), run.checkpoint())
	run.enter(0)
	assert_true(run.checkpoint().is_empty())
	assert_eq(EndlessOpsCheckpoint.save_run(run, TEST_SAVE), ERR_INVALID_DATA)
	run.visited.append(0)
	run.phase = EndlessOpsRun.Phase.UPGRADE
	run.health = 73.0
	run._offer()
	assert_eq(EndlessOpsCheckpoint.save_run(run, TEST_SAVE), OK)
	var loaded: EndlessOpsRun = EndlessOpsCheckpoint.load_run(TEST_SAVE)
	assert_eq(loaded.checkpoint(), run.checkpoint())
	assert_eq(loaded.offers, run.offers)
	assert_true(loaded.choose_upgrade(loaded.offers[0]))
	assert_eq(EndlessOpsCheckpoint.consume(TEST_SAVE), OK)
	assert_eq(EndlessOpsCheckpoint.load_run(TEST_SAVE), null)
	assert_true(loaded.enter(_next(loaded)))
	loaded.abandon()
	assert_eq(loaded.phase, EndlessOpsRun.Phase.LOST)
	assert_true(loaded.checkpoint().is_empty())


func test_invalid_or_future_checkpoint_is_rejected() -> void:
	var data: Dictionary = _run().checkpoint()
	data.version = 999
	assert_eq(EndlessOpsRun.resume(data), null)
	data = _run().checkpoint()
	data.levels[0] = 99
	assert_eq(EndlessOpsRun.resume(data), null)
	data = _run().checkpoint()
	data.visited = PackedInt32Array([0, 5])
	assert_eq(EndlessOpsRun.resume(data), null)
	data = _run().checkpoint()
	data.phase = EndlessOpsRun.Phase.ROOM
	assert_eq(EndlessOpsRun.resume(data), null)


func test_tutorial_and_battle_cannot_modify_checkpoint_file() -> void:
	var normal: EndlessOpsRun = _run()
	EndlessOpsCheckpoint.save_run(normal, TEST_SAVE)
	var before: String = FileAccess.get_file_as_string(TEST_SAVE)
	var tutorial: EndlessOpsRun = _run(5, true)
	assert_eq(EndlessOpsCheckpoint.save_run(tutorial, TEST_SAVE), ERR_INVALID_DATA)
	tutorial.enter(_next(tutorial))
	assert_eq(EndlessOpsCheckpoint.save_run(tutorial, TEST_SAVE), ERR_INVALID_DATA)
	assert_eq(FileAccess.get_file_as_string(TEST_SAVE), before)
	EndlessOpsCheckpoint.consume(TEST_SAVE)


func test_cosmetic_milestones_have_no_currency_and_tutorial_has_no_rewards() -> void:
	var run: EndlessOpsRun = _run()
	assert_true(run.reward_indices().is_empty())
	run.elites = 1
	assert_eq(run.reward_indices(), PackedInt32Array([0]))
	run.phase = EndlessOpsRun.Phase.WON
	assert_eq(run.reward_indices(), PackedInt32Array([0, 1]))
	run.elites = 3
	assert_eq(run.reward_indices(), PackedInt32Array([0, 1, 2]))
	run.tutorial = true
	assert_true(run.reward_indices().is_empty())


func test_tutorial_waits_for_real_action_and_uses_shared_simulation() -> void:
	var run: EndlessOpsRun = _run(1, true)
	assert_false(run.enter(0))
	assert_true(run.enter(1))
	var sim: BlasterOpsSimulation = _mode(run).create_simulation()
	for actor in sim.targets:
		assert_false(actor.spawned, "wave waits for the combat stage")
	for tick in 120:
		sim.step(InfiltrationIntent.new())
	assert_eq((sim.mission as BlasterOpsMissionState).stage_index, 0)
	assert_eq((sim.mission as BlasterOpsMissionState).action_progress, 0)
	assert_true((sim.mission as BlasterOpsMissionState).definition.tutorial)


func test_walk_every_tutorial_step_route_offer_and_boss_without_save() -> void:
	var service: Node = Engine.get_main_loop().root.get_node("SaveService")
	var before: Dictionary = service.unlocked.duplicate(true)
	var run: EndlessOpsRun = _run(197, true)
	var observed: PackedStringArray = []
	var routes: int = 0
	var offers: int = 0
	while run.phase in [EndlessOpsRun.Phase.ROUTE, EndlessOpsRun.Phase.UPGRADE]:
		if run.phase == EndlessOpsRun.Phase.UPGRADE:
			assert_true(run.choose_upgrade(run.offers[0]))
			offers += 1
			continue
		assert_true(run.enter(_next(run)))
		routes += 1
		var sim: BlasterOpsSimulation = _walk(run, observed)
		var mode: EndlessOpsMode = _mode(run)
		mode.finish(sim)
		assert_eq(mode.sealed.rating, 0)
		if run.nodes[run.current].step == 4:
			assert_eq(sim.targets.size(), 9)
			assert_eq((sim.mission as BlasterOpsMissionState).wave_index, 2)
		if run.phase == EndlessOpsRun.Phase.ROOM:
			break
	assert_eq(run.phase, EndlessOpsRun.Phase.WON)
	assert_eq(routes, 7)
	assert_eq(offers, 6)
	for key in ["ENDLESS_T_MOVE", "ENDLESS_T_DODGE", "ENDLESS_T_CUT", "ENDLESS_T_GUARD", "ENDLESS_T_POWER", "ENDLESS_CLEAR", "ENDLESS_REST", "ENDLESS_T_HOLD", "ENDLESS_BOSS"]:
		assert_true(key in observed, key)
	assert_eq(service.unlocked, before)
	assert_true(run.reward_indices().is_empty())
	print("ENDLESS_TUTORIAL_SECONDS ", run.ticks * Ticks.DELTA)
	assert_true(run.ticks >= 120 * 60 and run.ticks <= 240 * 60, "tutorial %.2f seconds" % (run.ticks * Ticks.DELTA))


func test_complete_seeded_run_from_route_to_three_phase_boss() -> void:
	var run: EndlessOpsRun = _run(197)
	var observed: PackedStringArray = []
	while run.phase in [EndlessOpsRun.Phase.ROUTE, EndlessOpsRun.Phase.UPGRADE, EndlessOpsRun.Phase.EVENT]:
		if run.phase == EndlessOpsRun.Phase.UPGRADE:
			run.choose_upgrade(run.offers[0])
			continue
		if run.phase == EndlessOpsRun.Phase.EVENT:
			run.choose_event(run.event_offers[0])
			continue
		run.enter(_next(run, EndlessOpsRoom.Kind.REST if run.health < 70.0 else EndlessOpsRoom.Kind.COMBAT))
		var sim: BlasterOpsSimulation = _walk(run, observed, PILOT_DAMAGE_SCALE)
		if run.room().kind == EndlessOpsRoom.Kind.BOSS:
			assert_eq((sim.mission as BlasterOpsMissionState).phase_index, 2)
		assert_true(run.complete(sim))
	assert_eq(run.phase, EndlessOpsRun.Phase.WON)
	assert_eq(run.visited.size(), 7)
	print("ENDLESS_RUN_SECONDS ", run.ticks * Ticks.DELTA, " PATH ", run.visited)


func test_heat_and_cadence_upgrades_have_useful_blade_alternatives() -> void:
	var run: EndlessOpsRun = _run()
	run._grant(0)
	run._grant(1)
	run._grant(7)
	assert_false(run.has_blaster())
	var config: BlasterOpsConfig = EndlessOpsBuilder.configuration(run)
	assert_almost(config.swing_recovery, BlasterOpsTraining.CONFIG.swing_recovery * 0.92)
	assert_almost(config.vigor, BlasterOpsTraining.CONFIG.vigor + 20.0)
	assert_almost(config.vigor_regeneration, BlasterOpsTraining.CONFIG.vigor_regeneration * 1.2)
	assert_almost(config.heat_capacity, BlasterOpsTraining.CONFIG.heat_capacity)
	assert_eq(run.upgrade_description(0), "ENDLESS_UP_CADENCE_BLADE")


func test_catalog_texts_and_tutorial_bindings_exist_in_both_languages() -> void:
	var keys: Dictionary = {}
	var file: FileAccess = FileAccess.open("res://localization/strings.csv", FileAccess.READ)
	file.get_csv_line()
	while not file.eof_reached():
		var row: PackedStringArray = file.get_csv_line()
		if row.size() == 3:
			keys[row[0]] = row[1] != "" and row[2] != ""
	var catalog: EndlessOpsCatalog = EndlessOpsRun.CATALOG
	for item in Array(catalog.rooms) + Array(catalog.chunks) + Array(catalog.upgrades) + Array(catalog.modifiers) + Array(catalog.rewards) + Array(catalog.events) + Array(catalog.bosses):
		assert_true(keys.get(item.name_key, false), item.name_key)
	for room in catalog.rooms:
		assert_true(keys.get(room.name_key + "_INFO", false), room.id)
	for item in Array(catalog.events) + Array(catalog.bosses):
		assert_true(keys.get(item.description_key, false), item.id)
	for boss in catalog.bosses:
		for phase in boss.phases:
			assert_true(keys.get(phase.title_key, false), phase.title_key)
	for shape in EndlessOpsRun.Shape.size():
		assert_true(keys.get("ENDLESS_SHAPE_%d" % shape, false), "shape %d" % shape)
	for upgrade in catalog.upgrades:
		assert_true(keys.get(upgrade.description_key, false), upgrade.id)
		if upgrade.blade_description_key != "":
			assert_true(keys.get(upgrade.blade_description_key, false), upgrade.id)
	for stage in catalog.tutorial_actions:
		assert_true(keys.get(stage.title_key, false), stage.title_key)
		for hint in stage.hint_actions:
			assert_true(BlasterOpsBindings.ACTIONS.has(hint), hint)
