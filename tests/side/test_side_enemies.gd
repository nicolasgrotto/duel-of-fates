extends TestCase

const CONFIG: CombatConfig = preload("res://data/balance/combat_config.tres")
const HERON: CharacterData = preload("res://data/characters/heron/heron.tres")
const PULL: PowerData = preload("res://data/powers/pull.tres")
const LIMIT: int = 600


func _enemy(id: String, tactic: SideEnemyData.Tactic, x: float) -> SideEnemyData:
	var enemy: SideEnemyData = SideEnemyData.new()
	enemy.character = load("res://data/characters/%s/%s.tres" % [id, id])
	enemy.tactic = tactic
	enemy.spawn = Vector2(x, 0.0)
	enemy.health_ratio = 1.0
	enemy.sight_range = 900.0
	enemy.vertical_range = 400.0
	enemy.attack_range = 700.0
	enemy.attack_interval = 2.0
	return enemy


func _stage(enemy: SideEnemyData) -> SideLevelData:
	var level: SideLevelData = SideLevelData.new()
	level.world_bounds = Rect2(-1000.0, -200.0, 2400.0, 900.0)
	level.platforms = [Rect2(-1000.0, -40.0, 2400.0, 40.0)]
	level.start_position = Vector2(-200.0, 0.0)
	level.exit_area = Rect2(1300.0, -10.0, 50.0, 90.0)
	level.needs_clear = false
	level.enemies = [enemy]
	return level


func _sim(enemy: SideEnemyData) -> SideSimulation:
	return SideSimulation.new(CONFIG, _stage(enemy), HERON)


func _run(sim: SideSimulation, controller: SideEnemyController, ticks: int, player_plan: Callable = Callable()) -> Array[CombatEvent.Type]:
	var intents: Array[Intent] = [Intent.new(), Intent.new()]
	var seen: Array[CombatEvent.Type] = []
	for tick in ticks:
		intents[0].clear()
		if player_plan.is_valid():
			player_plan.call(sim, intents[0])
		controller.produce(sim, 1, intents[1])
		sim.advance(intents)
		for index in sim.event_count:
			seen.append(sim.events[index].type)
	return seen


func _first_tick(sim: SideSimulation, controller: SideEnemyController, condition: Callable, player_plan: Callable = Callable()) -> int:
	var intents: Array[Intent] = [Intent.new(), Intent.new()]
	for tick in LIMIT:
		intents[0].clear()
		if player_plan.is_valid():
			player_plan.call(sim, intents[0])
		controller.produce(sim, 1, intents[1])
		sim.advance(intents)
		if condition.call(sim):
			return sim.tick
	return -1


func _bolt_flying(sim: SideSimulation) -> bool:
	for projectile in sim.projectiles:
		if projectile.active and projectile.kind == Projectile.Kind.BOLT and projectile.owner == 1:
			return true
	return false


func test_sniper_aims_for_its_full_charge_before_firing() -> void:
	var data: SideEnemyData = _enemy("holster", SideEnemyData.Tactic.SNIPER, 300.0)
	var sim: SideSimulation = _sim(data)
	var shot: int = _first_tick(sim, SideEnemyController.new(data), _bolt_flying)
	assert_gt(float(shot), float(Ticks.from_seconds(data.aim_seconds)), "the aim line shows for the whole charge")
	assert_eq(sim.aim_ticks[1], 0, "the charge resets after the shot")


func test_sniper_shot_is_returned_by_a_parry() -> void:
	var data: SideEnemyData = _enemy("holster", SideEnemyData.Tactic.SNIPER, 300.0)
	var sim: SideSimulation = _sim(data)
	var pilot: SideRoutePilot = SideRoutePilot.new()
	var defend: Callable = func(world: SideSimulation, intent: Intent) -> void:
		pilot._defend_against_bolt(world, intent)
	var seen: Array[CombatEvent.Type] = _run(sim, SideEnemyController.new(data), LIMIT, defend)
	assert_true(seen.has(CombatEvent.Type.BOLT_REFLECTED) or seen.has(CombatEvent.Type.BOLT_BLOCKED), "the guard answers the shot")


func test_grenade_marks_the_ground_before_it_lands_and_a_jump_escapes() -> void:
	var data: SideEnemyData = _enemy("ember", SideEnemyData.Tactic.GRENADIER, 300.0)
	var standing: SideSimulation = _sim(data)
	var marked: Callable = func(world: SideSimulation) -> bool:
		for hazard in world.hazards:
			if hazard.active:
				return true
		return false
	var marked_at: int = _first_tick(standing, SideEnemyController.new(data), marked)
	assert_gt(float(marked_at), 0.0, "the grenadier throws")
	var full: float = standing.player.health
	_run(standing, SideEnemyController.new(data), Ticks.from_seconds(data.grenade_delay) + 2)
	assert_lt(standing.player.health, full, "standing on the mark hurts")
	var jumper: SideSimulation = _sim(data)
	_first_tick(jumper, SideEnemyController.new(data), marked)
	var leap: Callable = func(world: SideSimulation, intent: Intent) -> void:
		for hazard in world.hazards:
			if hazard.active and hazard.delay_ticks == 14:
				intent.press(Intent.Command.JUMP)
	var before: float = jumper.player.health
	_run(jumper, SideEnemyController.new(data), Ticks.from_seconds(data.grenade_delay) + 2, leap)
	assert_eq(jumper.player.health, before, "a jump over the mark escapes")


func test_acrobat_leaps_between_marked_points_and_strikes_from_the_air() -> void:
	var data: SideEnemyData = _enemy("wasp", SideEnemyData.Tactic.ACROBAT, 300.0)
	data.attack_range = 90.0
	data.jump_points = PackedVector2Array([Vector2(300.0, 0.0), Vector2(60.0, 0.0), Vector2(-120.0, 0.0)])
	var sim: SideSimulation = _sim(data)
	var airborne_strike: Callable = func(world: SideSimulation) -> bool:
		var acrobat: FighterState = world.fighters[1]
		return acrobat.is_airborne() and acrobat.move != null
	assert_gt(float(_first_tick(sim, SideEnemyController.new(data), airborne_strike)), 0.0)


func test_adept_casts_its_power_with_the_power_windup() -> void:
	var data: SideEnemyData = _enemy("echo", SideEnemyData.Tactic.ADEPT, 300.0)
	data.powers = [PULL] as Array[PowerData]
	data.attack_range = 400.0
	var sim: SideSimulation = _sim(data)
	assert_eq(sim.fighters[1].powers[0], PULL)
	var seen: Array[CombatEvent.Type] = _run(sim, SideEnemyController.new(data), 300)
	assert_true(seen.has(CombatEvent.Type.POWER_STARTED))
	var started: int = seen.find(CombatEvent.Type.POWER_STARTED)
	var landed: int = seen.find(CombatEvent.Type.POWER_HIT)
	assert_true(landed == -1 or landed > started, "the windup comes before the effect")


func test_shooter_backs_off_turret_stays_and_guards_patrol() -> void:
	var shooter: SideEnemyData = _enemy("corsair", SideEnemyData.Tactic.SHOOTER, 0.0)
	shooter.retreat_range = 220.0
	var sim: SideSimulation = _sim(shooter)
	sim.player.x = -100.0
	var intent: Intent = Intent.new()
	SideEnemyController.new(shooter).produce(sim, 1, intent)
	assert_eq(intent.move_x, 1, "the shooter steps away from the player")
	var turret: SideEnemyData = _enemy("lynx", SideEnemyData.Tactic.TURRET, 0.0)
	turret.patrol_range = 200.0
	turret.sight_range = 10.0
	var fixed: SideSimulation = _sim(turret)
	SideEnemyController.new(turret).produce(fixed, 1, intent)
	assert_eq(intent.move_x, 0, "the turret never walks")
	var guard: SideEnemyData = _enemy("guardian", SideEnemyData.Tactic.BLADE, 500.0)
	guard.patrol_range = 80.0
	guard.sight_range = 10.0
	var patrol: SideSimulation = _sim(guard)
	var controller: SideEnemyController = SideEnemyController.new(guard)
	var reached: Array[float] = [INF, -INF]
	var intents: Array[Intent] = [Intent.new(), Intent.new()]
	for tick in 400:
		controller.produce(patrol, 1, intents[1])
		patrol.advance(intents)
		reached[0] = minf(reached[0], patrol.fighters[1].x)
		reached[1] = maxf(reached[1], patrol.fighters[1].x)
	assert_lt(reached[0], 440.0, "walks left of its post")
	assert_gt(reached[1], 560.0, "and back to the right")
	assert_lt(reached[1], 600.0, "without leaving its range")


func test_controllers_only_write_intent() -> void:
	for tactic in [SideEnemyData.Tactic.SNIPER, SideEnemyData.Tactic.GRENADIER, SideEnemyData.Tactic.ACROBAT, SideEnemyData.Tactic.ADEPT]:
		var ids: Dictionary = {SideEnemyData.Tactic.SNIPER: "holster", SideEnemyData.Tactic.GRENADIER: "ember", SideEnemyData.Tactic.ACROBAT: "wasp", SideEnemyData.Tactic.ADEPT: "echo"}
		var data: SideEnemyData = _enemy(ids[tactic], tactic, 300.0)
		data.jump_points = PackedVector2Array([Vector2(0.0, 0.0)])
		var sim: SideSimulation = _sim(data)
		var controller: SideEnemyController = SideEnemyController.new(data)
		var intents: Array[Intent] = [Intent.new(), Intent.new()]
		for tick in 120:
			var before: int = sim.capture().hash()
			controller.produce(sim, 1, intents[1])
			assert_eq(sim.capture().hash(), before, "tactic %d" % tactic)
			sim.advance(intents)
