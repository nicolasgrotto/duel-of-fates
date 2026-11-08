extends TestCase

const TEST_SAVE: String = "user://test_endless_secret_checkpoint.cfg"
const PLAYER_AT: Vector2 = Vector2(200, 416)


func _config() -> BlasterOpsConfig:
	return BlasterOpsTraining.CONFIG.duplicate() as BlasterOpsConfig


func _duelist_fixture() -> BlasterOpsFixture:
	var source: BlasterOpsArenaData = BlasterOpsFixture.arena([BlasterOpsFixture.enemy("duelist")] as Array[BlasterOpsEnemyData])
	source.enemies[0].position = Vector2(330, 416)
	var fixture: BlasterOpsFixture = BlasterOpsFixture.create(source)
	fixture.sim.player.position = PLAYER_AT
	return fixture


func _soldier_fixture(config: BlasterOpsConfig, at: Vector2) -> BlasterOpsFixture:
	var source: BlasterOpsArenaData = BlasterOpsFixture.arena([BlasterOpsFixture.enemy("soldier")] as Array[BlasterOpsEnemyData])
	source.enemies[0].position = at
	var fixture: BlasterOpsFixture = BlasterOpsFixture.create(source, null, config)
	fixture.sim.player.position = PLAYER_AT
	fixture.sim.player.health = 1000.0
	return fixture


func _swing_once(fixture: BlasterOpsFixture) -> void:
	while fixture.sim.player.swing_tick >= 0:
		fixture.step()
	fixture.intent.pressed = Intent.Command.HEAVY
	fixture.step()


func test_enemy_push_slides_over_ticks_and_keeps_the_full_distance() -> void:
	var fixture: BlasterOpsFixture = _duelist_fixture()
	var data: BlasterOpsEnemyData = BlasterOpsFixture.enemy("duelist")
	var actor: BlasterOpsActor = fixture.sim.targets[0] as BlasterOpsActor
	actor.casting_power = true
	var start: Vector2 = fixture.sim.player.position
	fixture.sim._release_enemy_power(0, data, actor)
	assert_eq(fixture.sim.player.position, start, "no displacement on the release tick")
	assert_eq(fixture.sim.state.push_total, Ticks.from_seconds(fixture.sim.operations.enemy_push_seconds))
	var previous_step: float = INF
	var position: Vector2 = start
	for tick in fixture.sim.state.push_total:
		fixture.sim._advance_push()
		var moved: float = fixture.sim.player.position.distance_to(position)
		assert_true(moved > 0.0 and moved < data.power_push * 0.25, "tick %d moved %f" % [tick, moved])
		assert_true(moved <= previous_step + 0.001, "the slide slows down")
		previous_step = moved
		position = fixture.sim.player.position
	assert_almost(fixture.sim.player.position.distance_to(start), data.power_push, 0.01)
	assert_eq(fixture.sim.state.push_ticks, 0)


func test_dodge_cancels_the_push() -> void:
	var fixture: BlasterOpsFixture = _duelist_fixture()
	var actor: BlasterOpsActor = fixture.sim.targets[0] as BlasterOpsActor
	actor.casting_power = true
	fixture.sim._release_enemy_power(0, BlasterOpsFixture.enemy("duelist"), actor)
	assert_gt(fixture.sim.state.push_ticks, 0)
	fixture.sim._start_dodge(fixture.intent)
	assert_eq(fixture.sim.state.push_ticks, 0)


func test_endless_cut_starts_stronger_without_touching_other_modes() -> void:
	var run: EndlessOpsRun = EndlessOpsRun.new(5)
	var config: BlasterOpsConfig = EndlessOpsBuilder.configuration(run)
	assert_almost(config.swing_damage, BlasterOpsTraining.CONFIG.swing_damage * EndlessOpsRun.CATALOG.blade_damage_scale)
	assert_almost(BlasterOpsTraining.CONFIG.swing_damage, 10.0)
	assert_almost(config.blade_spin_bonus, 0.0)
	assert_almost(BlasterOpsTraining.CONFIG.blade_spin_bonus, 0.0)


func test_blade_techniques_are_upgrades_with_caps() -> void:
	var run: EndlessOpsRun = EndlessOpsRun.new(5)
	var expected: Dictionary = {&"spin": [&"blade_spin_bonus", 0.8], &"riposte": [&"blade_riposte_bonus", 1.5], &"mercy": [&"blade_execute_ratio", 0.24], &"siphon": [&"blade_siphon", 3.0]}
	for index in EndlessOpsRun.CATALOG.upgrades.size():
		var upgrade: EndlessOpsUpgrade = EndlessOpsRun.CATALOG.upgrades[index]
		if expected.has(upgrade.id) or upgrade.id == &"reach":
			while run._grant(index):
				pass
	var config: BlasterOpsConfig = EndlessOpsBuilder.configuration(run)
	for id in expected:
		assert_almost(float(config.get(expected[id][0])), expected[id][1], 0.001, String(id))
	assert_almost(config.swing_reach, BlasterOpsTraining.CONFIG.swing_reach + 28.0)


func test_every_third_chained_cut_spins_all_around() -> void:
	var config: BlasterOpsConfig = _config()
	config.blade_spin_bonus = 0.4
	var fixture: BlasterOpsFixture = _soldier_fixture(config, PLAYER_AT + Vector2(-60, 0))
	var target: InfiltrationActor = fixture.sim.targets[0]
	target.health = 1000.0
	fixture.intent.aim = Vector2.RIGHT
	var spins: Array[bool] = []
	var hurt: Array[bool] = []
	for swing in 6:
		var before: float = target.health
		_swing_once(fixture)
		spins.append(fixture.sim.state.spin_swing)
		if fixture.sim.state.spin_swing:
			assert_almost(fixture.sim.swing_degrees(), 360.0)
			assert_almost(fixture.sim.swing_damage(), config.swing_damage * 1.4)
		while fixture.sim.player.swing_tick >= 0:
			fixture.step()
		hurt.append(target.health < before)
	assert_eq(spins, [false, false, true, false, false, true] as Array[bool])
	assert_eq(hurt, [false, false, true, false, false, true] as Array[bool], "only the spin reaches an enemy behind")


func test_a_pause_breaks_the_chain() -> void:
	var config: BlasterOpsConfig = _config()
	config.blade_spin_bonus = 0.4
	var fixture: BlasterOpsFixture = _soldier_fixture(config, Vector2(900, 700))
	_swing_once(fixture)
	_swing_once(fixture)
	fixture.step(Ticks.from_seconds(config.blade_chain_seconds) + config.swing_ticks() + 2)
	_swing_once(fixture)
	assert_eq(fixture.sim.state.chain_count, 1)
	assert_false(fixture.sim.state.spin_swing)


func test_riposte_strengthens_only_the_next_cut() -> void:
	var config: BlasterOpsConfig = _config()
	var plain: BlasterOpsFixture = _soldier_fixture(config, Vector2(900, 700))
	plain.sim._arm_riposte()
	assert_eq(plain.sim.state.riposte_ticks, 0, "no riposte without the upgrade")
	config = _config()
	config.blade_riposte_bonus = 0.75
	var fixture: BlasterOpsFixture = _soldier_fixture(config, Vector2(900, 700))
	fixture.sim._arm_riposte()
	_swing_once(fixture)
	assert_true(fixture.sim.state.riposte_swing)
	assert_almost(fixture.sim.swing_damage(), config.swing_damage * 1.75)
	_swing_once(fixture)
	assert_false(fixture.sim.state.riposte_swing)
	fixture.sim._arm_riposte()
	fixture.step(Ticks.from_seconds(config.blade_riposte_seconds) + 1)
	_swing_once(fixture)
	assert_false(fixture.sim.state.riposte_swing, "the riposte window expires")


func test_parrying_a_melee_strike_arms_the_riposte() -> void:
	var config: BlasterOpsConfig = _config()
	config.blade_riposte_bonus = 0.75
	var source: BlasterOpsArenaData = BlasterOpsFixture.arena([BlasterOpsFixture.enemy("crusher")] as Array[BlasterOpsEnemyData])
	source.enemies[0].position = PLAYER_AT + Vector2(40, 0)
	var fixture: BlasterOpsFixture = BlasterOpsFixture.create(source, null, config)
	fixture.sim.player.position = PLAYER_AT
	var actor: BlasterOpsActor = fixture.sim.targets[0] as BlasterOpsActor
	actor.aim = Vector2.LEFT
	actor.telegraph_aim = Vector2.LEFT
	fixture.sim.player.aim = Vector2.RIGHT
	fixture.sim.player.guard = true
	fixture.sim.player.parry_age = 0
	fixture.sim._resolve_enemy_melee(0, BlasterOpsFixture.enemy("crusher"), actor)
	assert_gt(fixture.sim.state.riposte_ticks, 0)


func test_mercy_finishes_low_enemies_but_never_the_boss() -> void:
	var config: BlasterOpsConfig = _config()
	config.blade_execute_ratio = 0.12
	var fixture: BlasterOpsFixture = _soldier_fixture(config, Vector2(900, 700))
	var maximum: float = fixture.sim.target_data[0].health
	fixture.sim.targets[0].health = 10.0 + maximum * 0.1
	assert_almost(fixture.sim._swing_hit(0, 10.0), 10.0 + maximum * 0.1)
	fixture.sim.targets[0].health = 10.0 + maximum * 0.5
	assert_almost(fixture.sim._swing_hit(0, 10.0), 10.0)
	var mission: BlasterOpsMissionData = BlasterOpsMode.INCURSIONS[6]
	var sim: BlasterOpsSimulation = BlasterOpsSimulation.new(config, mission.map, BlasterOpsTraining.PISTOL, mission)
	var boss: int = mission.phase_target
	sim.targets[boss].health = 11.0
	assert_almost(sim._swing_hit(boss, 10.0), 10.0)


func test_siphon_heals_only_on_a_landed_cut() -> void:
	var config: BlasterOpsConfig = _config()
	config.blade_siphon = 1.5
	var fixture: BlasterOpsFixture = _soldier_fixture(config, Vector2(900, 700))
	fixture.sim.player.health = 50.0
	fixture.sim._swing_hit(0, 10.0)
	assert_almost(fixture.sim.player.health, 51.5)
	fixture.sim._swing_hit(0, 0.0)
	assert_almost(fixture.sim.player.health, 51.5)
	fixture.sim.player.health = config.health
	fixture.sim._swing_hit(0, 10.0)
	assert_almost(fixture.sim.player.health, config.health)


func test_checkpoint_saved_before_the_techniques_still_resumes() -> void:
	var run: EndlessOpsRun = EndlessOpsRun.new(31)
	var data: Dictionary = run.checkpoint()
	data.levels = (data.levels as PackedInt32Array).slice(0, 8)
	var resumed: EndlessOpsRun = EndlessOpsRun.resume(data)
	assert_ne(resumed, null)
	assert_eq(resumed.levels.size(), EndlessOpsRun.CATALOG.upgrades.size())
	data.levels = PackedInt32Array([0]).duplicate()
	data.levels.resize(EndlessOpsRun.CATALOG.upgrades.size() + 1)
	assert_eq(EndlessOpsRun.resume(data), null)


func test_secrets_are_seeded_and_only_in_combat_or_elite_rooms() -> void:
	var found: int = 0
	var variants: Dictionary = {}
	for seed_value in 40:
		var a: EndlessOpsRun = EndlessOpsRun.new(seed_value)
		var b: EndlessOpsRun = EndlessOpsRun.new(seed_value)
		for index in a.nodes.size():
			assert_eq(a.nodes[index].secret, b.nodes[index].secret)
			assert_eq(a.nodes[index].secret_seed, b.nodes[index].secret_seed)
			if a.has_secret(index):
				found += 1
				variants[a.nodes[index].secret] = true
				assert_true(EndlessOpsRun.CATALOG.rooms[a.nodes[index].room].kind in [EndlessOpsRoom.Kind.COMBAT, EndlessOpsRoom.Kind.ELITE])
	assert_gt(found, 40)
	assert_eq(variants.size(), 2)
	var tutorial: EndlessOpsRun = EndlessOpsRun.new(3, true)
	for index in tutorial.nodes.size():
		assert_false(tutorial.has_secret(index))


func _flood(map: BlasterOpsArenaData, start: Vector2i, solid_covers: bool) -> Dictionary:
	var covers: Dictionary = {}
	for cover in map.covers:
		covers[cover.cell] = cover
	var seen: Dictionary = {start: true}
	var frontier: Array[Vector2i] = [start]
	while not frontier.is_empty():
		var cell: Vector2i = frontier.pop_back()
		for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + step
			if seen.has(next) or next.y < 0 or next.y >= map.rows.size() or next.x < 0 or next.x >= map.width():
				continue
			if map.is_solid(next.x, next.y) and not covers.has(next):
				continue
			if covers.has(next) and (solid_covers or not covers[next].door):
				continue
			seen[next] = true
			frontier.append(next)
	return seen


func test_secret_map_hides_a_pocket_behind_a_door_and_a_switch() -> void:
	for chunk in EndlessOpsRun.CATALOG.chunks:
		for variant in [EndlessOpsBuilder.Secret.DOOR, EndlessOpsBuilder.Secret.FALSE_WALL]:
			for secret_seed in [1, 77, 4242]:
				var map: BlasterOpsArenaData = EndlessOpsBuilder.map_for(chunk, PackedInt32Array(), EndlessOpsRun.Shape.OPEN, variant, secret_seed)
				var label: String = "%s %d %d" % [chunk.id, variant, secret_seed]
				assert_true(map.secret_cache.x >= 0, label)
				for row in map.rows:
					assert_eq(row.length(), map.width(), label)
				assert_false(map.is_solid(map.secret_cache.x, map.secret_cache.y), label)
				var doors: int = 0
				var switches: int = 0
				for cover in map.covers:
					if cover.door:
						doors += 1
						assert_true(cover.secret, label)
						assert_eq(cover.hidden, variant == EndlessOpsBuilder.Secret.FALSE_WALL, label)
					if cover.trigger:
						switches += 1
						assert_eq(map.rows[cover.cell.y].unicode_at(cover.cell.x), 35, label)
				assert_eq(doors, 1, label)
				assert_eq(switches, 1, label)
				var closed: Dictionary = _flood(map, chunk.entry, true)
				assert_false(closed.has(map.secret_cache), "pocket closed " + label)
				assert_true(closed.has(chunk.exit), "room still connected " + label)
				assert_true(_flood(map, chunk.entry, false).has(map.secret_cache), "pocket reachable once open " + label)
	var plain: BlasterOpsArenaData = EndlessOpsBuilder.map_for(EndlessOpsRun.CATALOG.chunks[0], PackedInt32Array())
	assert_eq(plain.secret_cache, Vector2i(-1, -1))
	assert_eq(plain.width(), EndlessOpsRun.CATALOG.chunks[0].region.size.x)


func _secret_room_run() -> EndlessOpsRun:
	for seed_value in 200:
		var run: EndlessOpsRun = EndlessOpsRun.new(seed_value)
		for index in run.nodes.size():
			if run.nodes[index].step == 0 and run.has_secret(index) and run.reachable(index):
				assert_true(run.enter(index))
				return run
	return null


func test_cutting_the_switch_opens_the_pocket_and_the_cache_grants_an_upgrade() -> void:
	var run: EndlessOpsRun = _secret_room_run()
	assert_ne(run, null)
	var mode: EndlessOpsMode = EndlessOpsMode.new(run, TEST_SAVE)
	mode.routed = false
	var sim: BlasterOpsSimulation = mode.create_simulation()
	sim.player.health = 100000.0
	var trigger: int = -1
	var door: int = -1
	for index in sim.arena.covers.size():
		if sim.arena.covers[index].data.trigger:
			trigger = index
		elif sim.arena.covers[index].data.secret:
			door = index
	assert_true(trigger >= 0 and door >= 0)
	var cell: Vector2i = sim.arena.covers[trigger].data.cell
	var stand: Vector2i = Vector2i(-1, -1)
	for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if not sim.map.is_solid(cell.x + step.x, cell.y + step.y) and sim.arena.cover_at(cell.x + step.x, cell.y + step.y) < 0:
			stand = cell + step
	assert_true(stand.x >= 0)
	var intent: InfiltrationIntent = InfiltrationIntent.new()
	var idle: Array[InfiltrationIntent] = []
	sim.step(intent, idle)
	assert_false(sim.state.secret_open)
	assert_gt(sim.arena.covers[door].health, 0.0)
	sim.player.position = (Vector2(stand) + Vector2.ONE * 0.5) * sim.map.tile_size
	intent.aim = Vector2(cell - stand)
	intent.pressed = Intent.Command.HEAVY
	var found: bool = false
	for tick in 40:
		sim.player.position = (Vector2(stand) + Vector2.ONE * 0.5) * sim.map.tile_size
		sim.step(intent, idle)
		intent.pressed = 0
		for event_index in sim.event_count:
			found = found or sim.events[event_index].type == InfiltrationEvent.Type.SECRET_FOUND
	assert_true(found)
	assert_true(sim.state.secret_open)
	assert_eq(sim.arena.covers[door].health, 0.0)
	assert_gt(sim.arena.covers[trigger].health, 0.0, "the switch never breaks")
	sim.player.position = sim.secret_cache_point
	sim.step(intent, idle)
	assert_true(sim.state.secret_claimed)
	var levels: int = 0
	for level in run.levels:
		levels += level
	sim.mission.outcome = InfiltrationMissionState.Outcome.COMPLETED
	assert_true(run.complete(sim))
	var after: int = 0
	for level in run.levels:
		after += level
	assert_true(run.secret_upgrade >= 0)
	assert_eq(after, levels + 1)


func test_enemy_fire_cannot_trip_the_switch() -> void:
	var run: EndlessOpsRun = _secret_room_run()
	var mode: EndlessOpsMode = EndlessOpsMode.new(run, TEST_SAVE)
	mode.routed = false
	var sim: BlasterOpsSimulation = mode.create_simulation()
	for index in sim.arena.covers.size():
		if sim.arena.covers[index].data.trigger:
			sim._damage_cover(index, 500.0, sim.cover_center(index))
			assert_false(sim.state.secret_open)
			assert_gt(sim.arena.covers[index].health, 0.0)
