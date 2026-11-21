class_name SideBodyResolver

const EDGE_TOLERANCE: float = 0.01


static func advance(sim: SideSimulation, fighter: FighterState) -> void:
	if fighter.state == FighterState.State.BLADE_LOCK:
		return
	var suspended: bool = fighter.state == FighterState.State.HELD and fighter.held_by_choke
	var config: CombatConfig = sim.config
	if fighter.on_ground and supporting_platform(sim, fighter) == -1:
		fighter.on_ground = false
		fighter.jumps_used = maxi(fighter.jumps_used, 1)
		if fighter.is_free():
			sim.change_state(fighter, FighterState.State.JUMPING)
	if not fighter.on_ground and not suspended:
		fighter.vy = maxf(fighter.vy - config.gravity * Ticks.DELTA, -config.max_fall_speed)
	_move_x(sim, fighter, fighter.vx * Ticks.DELTA)
	if not suspended:
		_move_y(sim, fighter, fighter.vy * Ticks.DELTA)
	var dropped: int = sim.dropped_platform[fighter.index]
	if dropped >= 0 and fighter.y < sim.level.one_way_platforms[dropped].end.y - EDGE_TOLERANCE:
		sim.dropped_platform[fighter.index] = -1


static func supporting_platform(sim: SideSimulation, fighter: FighterState, only_one_way: bool = false) -> int:
	var half: float = sim.config.body_width * 0.5
	if not only_one_way:
		var solids: SideSimulation.RectIndex = sim.solid_index
		solids.query(fighter.x - half, fighter.x + half)
		for hit in solids.count:
			var rect: Rect2 = solids.rects[solids.hits[hit]]
			if _overlaps_x(rect, fighter.x, half) and absf(fighter.y - rect.end.y) <= EDGE_TOLERANCE:
				return -2
	var ledges: SideSimulation.RectIndex = sim.one_way_index
	ledges.query(fighter.x - half, fighter.x + half)
	for hit in ledges.count:
		var index: int = ledges.hits[hit]
		var rect: Rect2 = ledges.rects[index]
		if index != sim.dropped_platform[fighter.index] and _overlaps_x(rect, fighter.x, half) and absf(fighter.y - rect.end.y) <= EDGE_TOLERANCE:
			return index
	return -1


static func wall_side(sim: SideSimulation, fighter: FighterState) -> int:
	var half: float = sim.config.body_width * 0.5
	var solids: SideSimulation.RectIndex = sim.solid_index
	solids.query(fighter.x - half - EDGE_TOLERANCE, fighter.x + half + EDGE_TOLERANCE)
	for hit in solids.count:
		var rect: Rect2 = solids.rects[solids.hits[hit]]
		if not _overlaps_y(rect, fighter.y, sim.config.body_height):
			continue
		if absf(fighter.x + half - rect.position.x) <= EDGE_TOLERANCE:
			return 1
		if absf(fighter.x - half - rect.end.x) <= EDGE_TOLERANCE:
			return -1
	return 0


static func separate(sim: SideSimulation, first: FighterState, second: FighterState) -> void:
	if BodyResolver._passes_through(sim.config, first) or BodyResolver._passes_through(sim.config, second):
		return
	if absf(first.y - second.y) >= sim.config.body_height:
		return
	var gap: float = second.x - first.x
	var overlap: float = sim.config.body_width - absf(gap)
	if overlap <= 0.0:
		return
	var direction: float = signf(gap) if gap != 0.0 else float(first.facing)
	var initial_first: float = first.x
	var initial_second: float = second.x
	_move_x(sim, first, -direction * overlap * 0.5, false)
	_move_x(sim, second, direction * (overlap - absf(first.x - initial_first)), false)
	_move_x(sim, first, -direction * maxf(0.0, overlap - absf(first.x - initial_first) - absf(second.x - initial_second)), false)


static func blocks_projectile(sim: SideSimulation, from: Vector2, to: Vector2, radius: float) -> bool:
	var solids: SideSimulation.RectIndex = sim.solid_index
	solids.query(minf(from.x, to.x) - radius, maxf(from.x, to.x) + radius)
	for hit in solids.count:
		if _sweeps_rect(solids.rects[solids.hits[hit]].grow(radius), from, to):
			return true
	return false


static func _sweeps_rect(rect: Rect2, from: Vector2, to: Vector2) -> bool:
	var travel: Vector2 = to - from
	var near_at: float = 0.0
	var far_at: float = 1.0
	for axis in 2:
		if is_zero_approx(travel[axis]):
			if from[axis] < rect.position[axis] or from[axis] > rect.end[axis]:
				return false
			continue
		var first: float = (rect.position[axis] - from[axis]) / travel[axis]
		var last: float = (rect.end[axis] - from[axis]) / travel[axis]
		near_at = maxf(near_at, minf(first, last))
		far_at = minf(far_at, maxf(first, last))
		if near_at > far_at:
			return false
	return true


static func _move_x(sim: SideSimulation, fighter: FighterState, distance: float, stops: bool = true) -> void:
	if is_zero_approx(distance):
		return
	var half: float = sim.config.body_width * 0.5
	var desired: float = fighter.x + distance
	var bounds: Rect2 = sim.movement_bounds(fighter)
	var next: float = clampf(desired, bounds.position.x + half, bounds.end.x - half)
	var solids: SideSimulation.RectIndex = sim.solid_index
	solids.query(minf(fighter.x, desired) - half, maxf(fighter.x, desired) + half)
	for hit in solids.count:
		var rect: Rect2 = solids.rects[solids.hits[hit]]
		if not _overlaps_y(rect, fighter.y, sim.config.body_height):
			continue
		if distance > 0.0 and fighter.x + half <= rect.position.x + EDGE_TOLERANCE:
			next = minf(next, rect.position.x - half)
		elif distance < 0.0 and fighter.x - half >= rect.end.x - EDGE_TOLERANCE:
			next = maxf(next, rect.end.x + half)
	if stops and next != desired:
		fighter.vx = 0.0
	fighter.x = next


static func _move_y(sim: SideSimulation, fighter: FighterState, distance: float) -> void:
	var half: float = sim.config.body_width * 0.5
	var height: float = sim.config.body_height
	var next: float = fighter.y + distance
	var solids: SideSimulation.RectIndex = sim.solid_index
	solids.query(fighter.x - half, fighter.x + half)
	if distance > 0.0:
		var desired: float = next
		for hit in solids.count:
			var rect: Rect2 = solids.rects[solids.hits[hit]]
			if _overlaps_x(rect, fighter.x, half) and fighter.y + height <= rect.position.y + EDGE_TOLERANCE:
				next = minf(next, rect.position.y - height)
		if next < desired:
			fighter.vy = 0.0
		fighter.y = next
		return
	if fighter.on_ground:
		return
	var landing: float = -INF
	for hit in solids.count:
		var rect: Rect2 = solids.rects[solids.hits[hit]]
		if _can_land(rect, fighter, next, half):
			landing = maxf(landing, rect.end.y)
	var ledges: SideSimulation.RectIndex = sim.one_way_index
	ledges.query(fighter.x - half, fighter.x + half)
	for hit in ledges.count:
		var index: int = ledges.hits[hit]
		var rect: Rect2 = ledges.rects[index]
		if index != sim.dropped_platform[fighter.index] and _can_land(rect, fighter, next, half):
			landing = maxf(landing, rect.end.y)
	if landing == -INF:
		fighter.y = next
	else:
		sim.land_on(fighter, landing)


static func _can_land(rect: Rect2, fighter: FighterState, next: float, half: float) -> bool:
	return _overlaps_x(rect, fighter.x, half) and fighter.y >= rect.end.y - EDGE_TOLERANCE and next <= rect.end.y


static func _overlaps_x(rect: Rect2, x: float, half: float) -> bool:
	return x + half > rect.position.x + EDGE_TOLERANCE and x - half < rect.end.x - EDGE_TOLERANCE


static func _overlaps_y(rect: Rect2, y: float, height: float) -> bool:
	return y + height > rect.position.y + EDGE_TOLERANCE and y < rect.end.y - EDGE_TOLERANCE
