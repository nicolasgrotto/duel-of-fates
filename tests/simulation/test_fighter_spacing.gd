extends TestCase

var duel: DuelFixture


func before_each() -> void:
	duel = DuelFixture.versus(&"guardian", &"shadow")


func _centers() -> float:
	return absf(duel.fighter(1).x - duel.fighter(0).x)


func test_walking_into_each_other_stops_at_the_spacing() -> void:
	duel.place(80.0)
	duel.intents[0].move_x = 1
	duel.intents[1].move_x = -1
	var closest: float = INF
	for tick in 120:
		duel.step()
		closest = minf(closest, _centers())
	assert_almost(_centers(), duel.sim.config.spacing(), 0.01)
	assert_true(closest >= duel.sim.config.spacing() - 0.01, "closest %f" % closest)


func test_a_crowded_pair_drifts_apart_without_jumping() -> void:
	duel.place(0.0)
	var config: CombatConfig = duel.sim.config
	var step: float = config.spacing_push_speed * Ticks.to_seconds(1)
	var previous: float = _centers()
	for tick in 10:
		duel.step()
		assert_true(_centers() - previous <= step + 0.01, "tick %d moved %f" % [tick, _centers() - previous])
		previous = _centers()
	assert_almost(_centers(), config.spacing(), 0.01)


func test_bodies_still_never_overlap_while_pushed_hard() -> void:
	duel.place(0.0)
	duel.fighter(1).x = duel.fighter(0).x + 10.0
	duel.step()
	assert_true(_centers() >= duel.sim.config.body_width - 0.01, "centers %f" % _centers())


func test_the_spacing_waits_for_both_feet_on_the_ground() -> void:
	duel.place(10.0)
	duel.press(0, Intent.Command.JUMP)
	duel.step(1)
	duel.step(4)
	assert_true(duel.fighter(0).is_airborne())
	var near: float = duel.sim.config.body_width + 10.0
	assert_true(_centers() <= near + 0.01, "no soft push while one of them is in the air: %f" % _centers())


func test_the_spin_around_the_opponent_lands_outside_the_spacing() -> void:
	var config: CombatConfig = duel.sim.config
	duel.place(30.0)
	duel.intents[0].move_x = 1
	duel.press(0, Intent.Command.DODGE)
	duel.step(1)
	duel.intents[0].move_x = 0
	assert_eq(duel.fighter(0).dodge_kind, FighterState.DodgeKind.SPIN)
	duel.step(Ticks.from_seconds(config.spin_dodge_duration))
	assert_gt(duel.fighter(0).x, duel.fighter(1).x)
	assert_true(_centers() >= config.spacing(), "landed at %f" % _centers())
	var landed: float = duel.fighter(0).x
	duel.step(10)
	assert_almost(duel.fighter(0).x, landed, 0.01, "no push after landing")
