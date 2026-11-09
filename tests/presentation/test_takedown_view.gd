extends TestCase

const CONFIG: InfiltrationConfig = preload("res://data/balance/infiltration_config.tres")
const SENTRY: InfiltrationEnemyData = preload("res://data/infiltration/enemies/sentry.tres")


func _sim() -> InfiltrationSimulation:
	var map: InfiltrationMapData = InfiltrationMapData.new()
	map.rows = PackedStringArray(["################", "#..............#", "#..............#", "#..............#", "#..............#", "#..............#", "#..............#", "#..............#", "#..............#", "#..............#", "#..............#", "################"])
	map.player_spawn = Vector2(536, 352)
	var placement: InfiltrationEnemyPlacement = InfiltrationEnemyPlacement.new()
	placement.enemy = SENTRY.duplicate() as InfiltrationEnemyData
	placement.enemy.rotation_degrees = 0.0
	placement.position = Vector2(480, 352)
	placement.direction = Vector2.LEFT
	map.enemies.append(placement)
	return InfiltrationSimulation.new(CONFIG, map)


func _take_down(sim: InfiltrationSimulation, view: InfiltrationView) -> void:
	var controller: InfiltrationEnemyController = InfiltrationEnemyController.new(sim.map, sim.targets.size())
	var intent: InfiltrationIntent = InfiltrationIntent.new()
	intent.aim = Vector2.LEFT
	intent.pressed = Intent.Command.HEAVY
	sim.step(intent, controller.produce_all(sim))
	for index in sim.event_count:
		view.on_event(sim.events[index])


func test_takedown_plays_a_thrust_then_a_fall() -> void:
	var sim: InfiltrationSimulation = _sim()
	var view: InfiltrationView = InfiltrationView.new()
	view.setup(sim, InfiltrationLook.new())
	_take_down(sim, view)
	assert_eq(sim.targets[0].health, 0.0, "the simulation already removed the target")
	assert_gt(view.takedown_thrust(), 0.0, "the blade thrusts at once")
	view._process(CONFIG.takedown_thrust_seconds + 0.01)
	assert_eq(view.takedown_thrust(), 0.0, "the thrust is short")
	assert_gt(view.takedown_progress(0), 0.0)
	assert_lt(view.takedown_progress(0), 1.0, "the body is still falling")
	view._process(CONFIG.takedown_fall_seconds)
	assert_eq(view.takedown_progress(0), 1.0, "the body is gone after the fall")
	view.free()


func test_takedown_thrust_points_at_the_victim() -> void:
	var sim: InfiltrationSimulation = _sim()
	var view: InfiltrationView = InfiltrationView.new()
	view.setup(sim, InfiltrationLook.new())
	var victim: Vector2 = sim.targets[0].position
	var from: Vector2 = sim.player.position
	_take_down(sim, view)
	assert_almost(view._fallen_aims[0].dot((victim - from).normalized()), 1.0)
	view.free()
