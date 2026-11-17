extends TestCase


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
	assert_false(route.opens_after(fighter), "before the link")
	fighter.chain_index = 1
	assert_true(route.opens_after(fighter))
	fighter.move_landed = false
	assert_false(route.opens_after(fighter), "no contact")
	route.needs_contact = false
	assert_true(route.opens_after(fighter))
