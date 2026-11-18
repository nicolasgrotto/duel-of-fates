extends TestCase

const CONFIG: CombatConfig = preload("res://data/balance/combat_config.tres")
const HERON: CharacterData = preload("res://data/characters/heron/heron.tres")
const GUARDIAN: CharacterData = preload("res://data/characters/guardian/guardian.tres")
const BOLT: BoltData = preload("res://data/bolts/standard_bolt.tres")
const TUTORIAL: SideLevelData = preload("res://data/side/levels/tutorial.tres")


func _stage(enemy_count: int = 0) -> SideLevelData:
	var level: SideLevelData = SideLevelData.new()
	level.world_bounds = Rect2(-900.0, -200.0, 1800.0, 800.0)
	level.platforms = [Rect2(-900.0, -40.0, 1100.0, 40.0), Rect2(290.0, 0.0, 60.0, 200.0), Rect2(480.0, -40.0, 420.0, 40.0)]
	level.one_way_platforms = [Rect2(-130.0, 100.0, 180.0, 12.0)]
	level.checkpoints = PackedVector2Array([Vector2(-110.0, 0.0)])
	level.exit_area = Rect2(810.0, -10.0, 60.0, 90.0)
	for index in enemy_count:
		var enemy: SideEnemyData = SideEnemyData.new()
		enemy.character = GUARDIAN
		enemy.health_ratio = 1.0
		enemy.spawn = Vector2(60.0 + 46.0 * index, 0.0)
		level.enemies.append(enemy)
	return level


func _press(sim: SideSimulation, command: Intent.Command, held: int = 0, direction: int = 0) -> void:
	var input: Intent = Intent.new()
	input.press(command)
	input.held |= held
	input.move_x = direction
	sim.step(input, Intent.new())


func _neutral(sim: SideSimulation, ticks: int = 1) -> void:
	var input: Intent = Intent.new()
	for index in ticks:
		sim.step(input, input)


func _bolt(sim: SideSimulation, shooter: int, at: Vector2, speed: float) -> Projectile:
	BoltResolver.fire(sim, sim.fighters[shooter], BOLT)
	for projectile in sim.projectiles:
		if projectile.active and projectile.shooter == shooter and projectile.owner == shooter:
			projectile.x = at.x
			projectile.y = at.y
			projectile.vx = speed
			return projectile
	return null


func test_soft_lock_respects_radius_direction_and_guard() -> void:
	var level: SideLevelData = _stage(1)
	level.enemies[0].spawn.x = -230.0
	var sim: SideSimulation = SideSimulation.new(CONFIG, level, HERON)
	_neutral(sim)
	assert_eq(sim.player.facing, 1)
	sim.fighters[1].x = -130.0
	_neutral(sim)
	assert_eq(sim.player.facing, -1)
	_press(sim, Intent.Command.BLOCK, 0, 1)
	assert_eq(sim.player.facing, 1)
	_neutral(sim)
	assert_eq(sim.player.facing, 1)
	sim.kill(sim.fighters[1], sim.player, null)
	assert_eq(sim.target_of(sim.player), null)


func test_platform_landing_and_drop() -> void:
	var level: SideLevelData = _stage()
	level.start_position = Vector2(0.0, 207.0)
	var sim: SideSimulation = SideSimulation.new(CONFIG, level, HERON)
	_neutral(sim, 35)
	assert_almost(sim.player.y, 112.0)
	assert_true(sim.player.on_ground)
	_press(sim, Intent.Command.JUMP, Intent.Command.EVADE)
	assert_eq(sim.platform_drops, 1)
	assert_false(sim.player.on_ground)
	_neutral(sim, 34)
	assert_almost(sim.player.y, 0.0)
	assert_true(sim.player.on_ground)


func test_wall_jump_uses_solid_stage_wall() -> void:
	var sim: SideSimulation = SideSimulation.new(CONFIG, _stage(), HERON)
	sim.player.x = 290.0 - sim.config.body_width * 0.5
	sim.player.y = 80.0
	sim.player.on_ground = false
	sim.change_state(sim.player, FighterState.State.JUMPING)
	sim.player.jumps_used = 2
	_press(sim, Intent.Command.JUMP)
	assert_eq(sim.player.last_wall, 1)
	assert_lt(sim.player.vx, 0.0)
	assert_gt(sim.player.vy, 0.0)


func test_pit_returns_to_checkpoint_and_reports_damage() -> void:
	var sim: SideSimulation = SideSimulation.new(CONFIG, _stage(), HERON)
	sim.player.x = -110.0
	_neutral(sim)
	assert_eq(sim.checkpoint, 0)
	sim.player.x = 400.0
	sim.player.y = -210.0
	sim.player.on_ground = false
	_neutral(sim)
	assert_eq(sim.pit_falls, 1)
	assert_almost(sim.player.x, -110.0)
	assert_almost(sim.damage_taken, sim.settings.pit_damage)
	assert_almost(sim.player.health, sim.player.max_health - sim.settings.pit_damage)


func test_swing_hits_multiple_targets_once() -> void:
	var sim: SideSimulation = SideSimulation.new(CONFIG, _stage(2), GUARDIAN)
	var hits: PackedInt32Array = PackedInt32Array([0, 0, 0])
	var intent: Intent = Intent.new()
	intent.press(Intent.Command.LIGHT)
	for index in 65:
		sim.step(intent, Intent.new())
		intent.clear()
		for n in sim.event_count:
			var event: CombatEvent = sim.events[n]
			if event.type == CombatEvent.Type.HIT and event.source == 0:
				hits[event.target] += 1
	assert_eq(hits, PackedInt32Array([0, 1, 1]))


func test_timed_rear_reflect_and_untimed_guard() -> void:
	var sim: SideSimulation = SideSimulation.new(CONFIG, _stage(1), HERON)
	sim.fighters[1].x = -220.0
	_press(sim, Intent.Command.BLOCK, 0, 1)
	sim.player.parry_ticks = sim.player.perfect_parry_ticks
	var back: Projectile = _bolt(sim, 1, Vector2(-33.0, 70.0), 600.0)
	_neutral(sim)
	assert_eq(back.owner, 0)
	assert_lt(back.vx, 0.0)
	assert_almost(back.vy, 0.0)
	assert_eq(sim.player.facing, 1)
	back.active = false
	sim.player.parry_ticks = FighterState.NO_PARRY
	_bolt(sim, 1, Vector2(-33.0, 70.0), 600.0)
	_neutral(sim)
	assert_gt(sim.damage_taken, 0.0)


func test_perfect_rear_reflect_aims_at_shooter_and_precision_chains() -> void:
	var sim: SideSimulation = SideSimulation.new(CONFIG, _stage(2), HERON)
	sim.fighters[1].x = -210.0
	sim.fighters[2].x = -300.0
	sim.fighters[1].y = 80.0
	_press(sim, Intent.Command.BLOCK, 0, 1)
	var reflected: Projectile = _bolt(sim, 1, Vector2(-33.0, 70.0), 600.0)
	_neutral(sim)
	assert_eq(reflected.owner, 0)
	assert_gt(reflected.vy, 0.0)
	reflected.active = false
	sim.change_state(sim.player, FighterState.State.IDLE)
	_bolt(sim, 1, Vector2(-33.0, 70.0), 600.0)
	_press(sim, Intent.Command.EVADE, 0, 1)
	assert_eq(sim.player.evade_streak, 1)
	_bolt(sim, 2, Vector2(sim.player.x - 32.0, 70.0), 600.0)
	_press(sim, Intent.Command.EVADE, 0, 1)
	assert_eq(sim.player.evade_streak, 2)
	assert_almost(sim.damage_taken, 0.0)


func test_snapshot_replays_every_side_state() -> void:
	var sim: SideSimulation = SideSimulation.new(CONFIG, _stage(2), HERON, 14)
	var input: Intent = Intent.new()
	input.move_x = 1
	_neutral(sim, 2)
	var checkpoint: Dictionary = sim.capture()
	for index in 22:
		sim.step(input, input)
	var expected: Dictionary = sim.capture()
	sim.restore(checkpoint)
	for index in 22:
		sim.step(input, input)
	assert_eq(sim.capture(), expected)


func test_tutorial_checks_each_action_in_the_real_stage() -> void:
	var sim: SideSimulation = SideSimulation.new(CONFIG, TUTORIAL, HERON)
	var input: Intent = Intent.new()
	input.move_x = 1
	for index in 28:
		sim.step(input, Intent.new())
	assert_eq(sim.tutorial.step, SideTutorial.Step.DOUBLE_JUMP)
	_press(sim, Intent.Command.JUMP)
	_press(sim, Intent.Command.JUMP)
	assert_eq(sim.tutorial.step, SideTutorial.Step.DROP)
	sim._place(sim.player, Vector2(-1380.0, 130.0), 1)
	_press(sim, Intent.Command.JUMP, Intent.Command.EVADE)
	assert_eq(sim.tutorial.step, SideTutorial.Step.WALL_JUMP)
	sim._place(sim.player, Vector2(-1160.0 - sim.config.body_width * 0.5, 75.0), 1)
	sim.change_state(sim.player, FighterState.State.JUMPING)
	_press(sim, Intent.Command.JUMP)
	assert_eq(sim.tutorial.step, SideTutorial.Step.DASH)
	_press(sim, Intent.Command.DODGE)
	assert_eq(sim.tutorial.step, SideTutorial.Step.HIT)
	sim._place(sim.player, Vector2(-438.0, 0.0), 1)
	_press(sim, Intent.Command.LIGHT)
	_neutral(sim, 60)
	assert_eq(sim.tutorial.step, SideTutorial.Step.GUARD)
	_press(sim, Intent.Command.BLOCK)
	assert_eq(sim.tutorial.step, SideTutorial.Step.RETURN)
	sim._place(sim.player, Vector2(570.0, 0.0), 1)
	_bolt(sim, 2, Vector2(537.0, 70.0), 600.0)
	_press(sim, Intent.Command.BLOCK, 0, 1)
	assert_eq(sim.tutorial.step, SideTutorial.Step.EVADE)
	sim.change_state(sim.player, FighterState.State.IDLE)
	_bolt(sim, 2, Vector2(537.0, 70.0), 600.0)
	_press(sim, Intent.Command.EVADE, 0, 1)
	assert_eq(sim.tutorial.step, SideTutorial.Step.SHOVE)
	sim._place(sim.player, Vector2(1200.0, 0.0), 1)
	sim.change_state(sim.fighters[3], FighterState.State.BLOCKING)
	_press(sim, Intent.Command.LIGHT, Intent.Command.BLOCK)
	_neutral(sim, 32)
	assert_eq(sim.tutorial.step, SideTutorial.Step.EXIT)
	sim._place(sim.player, Vector2(1690.0, 0.0), 1)
	_neutral(sim)
	assert_true(sim.won)
	assert_eq(sim.tutorial.step, SideTutorial.Step.COMPLETE)
