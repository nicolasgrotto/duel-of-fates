extends TestCase

const HARD: AiDifficultyData = preload("res://data/balance/ai/difficulty_hard.tres")
const OPENING_GAP: float = 90.0
const CLOSERS: Array[StringName] = [&"shadow", &"wasp", &"awakened_shadow"]


func _every_route() -> Array[ChainRoute]:
	var found: Array[ChainRoute] = []
	for id in CharacterRoster.IDS + CharacterRoster.VARIANTS:
		var data: CharacterData = CharacterRoster.character(id)
		var moves: Array = data.light_chain + [data.heavy, data.forward_heavy, data.technique_forward, data.technique_back, data.technique_air]
		for move in moves:
			if move != null:
				found.append_array((move as MoveData).routes)
	return found


func test_every_route_has_a_destination() -> void:
	for route in _every_route():
		assert_true(route.move != null or route.own_heavy, "route %s" % route.trigger)


func test_follow_ups_open_without_contact_and_without_a_gap() -> void:
	var seen: int = 0
	for route in _every_route():
		if route.trigger == ChainRoute.Trigger.SPECIAL or route.trigger == ChainRoute.Trigger.AUTO:
			seen += 1
			assert_false(route.needs_contact)
			assert_false(route.leaves_gap)
	assert_gt(float(seen), 0.0, "the cast has follow-ups")


func test_heavy_routes_need_contact_and_leave_a_gap() -> void:
	for route in _every_route():
		if route.trigger == ChainRoute.Trigger.HEAVY:
			assert_true(route.needs_contact)
			assert_true(route.leaves_gap)


func test_own_heavy_points_at_the_fighter_heavy() -> void:
	var route: ChainRoute = ChainRoute.new()
	route.own_heavy = true
	var data: CharacterData = CharacterRoster.character(&"shadow")
	assert_eq(route.target(data), data.heavy)


func test_a_route_opens_only_from_its_link_and_after_contact() -> void:
	var duel: DuelFixture = DuelFixture.versus(&"shadow", &"guardian")
	var fighter: FighterState = duel.fighter(0)
	var route: ChainRoute = ChainRoute.new()
	route.from_link = 1
	fighter.chain_index = 0
	fighter.move_landed = true
	assert_false(AttackState.route_opens(route, fighter), "before the link")
	fighter.chain_index = 1
	assert_true(AttackState.route_opens(route, fighter))
	fighter.move_landed = false
	assert_false(AttackState.route_opens(route, fighter), "no contact")
	route.needs_contact = false
	assert_true(AttackState.route_opens(route, fighter))


func _light_into_recovery(duel: DuelFixture, link: int) -> void:
	duel.press(0, Intent.Command.LIGHT)
	duel.step_until(func() -> bool: return duel.fighter(0).chain_index == link and duel.fighter(0).move_phase == FighterState.Phase.RECOVERY, 90)


func _press_heavy_and_watch(duel: DuelFixture) -> void:
	duel.press(0, Intent.Command.HEAVY)
	duel.step_until(func() -> bool: return duel.fighter(0).move == null or duel.fighter(0).move.is_heavy(), 60)


func test_only_the_aggressive_style_closes_with_a_heavy() -> void:
	for id in CharacterRoster.IDS + CharacterRoster.VARIANTS:
		var data: CharacterData = CharacterRoster.character(id)
		var closes: bool = data.light_routes().any(func(route: ChainRoute) -> bool: return route.trigger == ChainRoute.Trigger.HEAVY)
		assert_eq(closes, data.combat_style.id == &"aggressive", String(id))


func test_light_light_heavy_closes_the_sequence() -> void:
	for id in CLOSERS:
		var duel: DuelFixture = DuelFixture.versus(id, &"guardian")
		duel.place(OPENING_GAP)
		_light_into_recovery(duel, 0)
		_light_into_recovery(duel, 1)
		assert_true(duel.fighter(0).move_landed, "%s second light landed" % id)
		_press_heavy_and_watch(duel)
		assert_eq(duel.fighter(0).move, duel.fighter(0).character.heavy, String(id))
		assert_eq(duel.fighter(0).chain_index, 2, "%s closes as the third beat" % id)


func test_no_closer_after_the_first_light() -> void:
	var duel: DuelFixture = DuelFixture.versus(&"shadow", &"guardian")
	duel.place(OPENING_GAP)
	_light_into_recovery(duel, 0)
	_press_heavy_and_watch(duel)
	assert_true(duel.fighter(0).move == null or duel.fighter(0).chain_index == 0, "a heavy after one light starts fresh, never as a route")


func test_no_closer_after_a_whiff() -> void:
	var duel: DuelFixture = DuelFixture.versus(&"shadow", &"guardian")
	duel.place(400.0)
	duel.press(0, Intent.Command.LIGHT)
	duel.step_until(func() -> bool: return duel.fighter(0).move_phase == FighterState.Phase.RECOVERY, 60)
	assert_false(duel.fighter(0).move_landed)
	_press_heavy_and_watch(duel)
	assert_true(duel.fighter(0).move == null or duel.fighter(0).chain_index == 0)


func test_the_closer_is_never_guaranteed() -> void:
	var duel: DuelFixture = DuelFixture.versus(&"shadow", &"guardian")
	duel.place(OPENING_GAP)
	_light_into_recovery(duel, 0)
	_light_into_recovery(duel, 1)
	_press_heavy_and_watch(duel)
	var heavy: MoveData = duel.fighter(0).character.heavy
	var gap: int = Ticks.from_seconds(duel.sim.config.heavy_chain_gap)
	assert_true(duel.fighter(1).stun_ticks + gap <= heavy.startup_ticks(), "the rival acts before the closing blade")


func test_no_route_runs_past_four_blows() -> void:
	for id in CLOSERS:
		var data: CharacterData = CharacterRoster.character(id)
		for route in data.light_routes():
			var after: int = 1 if route.target(data).chained(ChainRoute.Trigger.HEAVY) != null else 0
			assert_true(route.to_link >= 0, "%s closer has a fixed beat" % id)
			assert_lt(float(route.to_link + 2 + after), 4.5, String(id))


func test_ai_plans_the_closer_only_with_the_route() -> void:
	var controller: AiController = AiController.new(HARD, DuelFixture.character(&"shadow").ai_profile, 3)
	var duel: DuelFixture = DuelFixture.versus(&"shadow", &"forge")
	var wanted: bool = false
	for attempt in 20:
		controller._chain_left = 0
		controller._plan_closer(duel.fighter(0))
		wanted = wanted or controller._wants_closer
		if controller._wants_closer:
			assert_gt(float(controller._chain_left), 0.5, "two lights before closing")
	assert_true(wanted)
	controller._plan_closer(duel.fighter(1))
	assert_false(controller._wants_closer)


func test_ai_never_turns_an_unplanned_heavy_into_the_closer() -> void:
	var controller: AiController = AiController.new(HARD, DuelFixture.character(&"shadow").ai_profile, 3)
	var duel: DuelFixture = DuelFixture.versus(&"shadow", &"forge")
	var me: FighterState = duel.fighter(0)
	me.move = me.character.light_chain[1]
	me.chain_index = 1
	controller._press_command = Intent.Command.HEAVY
	controller._wants_closer = false
	assert_true(controller._holds_for_closer(me), "an unplanned heavy waits for the light to end")
	controller._wants_closer = true
	assert_false(controller._holds_for_closer(me))
	controller._wants_closer = false
	me.chain_index = 0
	assert_false(controller._holds_for_closer(me), "outside the closer beat the press goes through")
	controller._press_command = Intent.Command.LIGHT
	me.chain_index = 1
	assert_false(controller._holds_for_closer(me))
