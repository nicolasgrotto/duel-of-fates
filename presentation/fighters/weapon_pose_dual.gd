extends WeaponPoseStrategy

const OFF_SWAY: float = 6.0
const OFF_SWING: float = 40.0
const THROW_OFFSET: Vector2 = Vector2(-4.0, 12.0)
const GUARD_BLEND_FLOOR: float = 0.01


func holds_two_blades() -> bool:
	return true


func place_off_hand(solver: PoseSolver, _fighter: FighterState, pose: RigPose, _direction: Vector2) -> void:
	pose.off_hand = solver.family.off_guard_hand + pose.pelvis


func catch_throw(pose: RigPose) -> void:
	pose.off_hand = PoseSolver.THROW_CATCH_HAND + THROW_OFFSET


func throw_off_hand(ramp: float, swing: float) -> Vector2:
	return PoseSolver.THROW_WINDUP_GRIP.lerp(PoseSolver.THROW_RELEASE_GRIP, swing).lerp(PoseSolver.RELAXED_HAND, 1.0 - ramp) + THROW_OFFSET


func place_second_blade(solver: PoseSolver, fighter: FighterState, pose: RigPose, off_free: bool) -> void:
	var family: MotionFamily = solver.family
	var sway: float = sin(solver.time * 1.7 + 1.3) * family.sway * 2.0
	pose.off_blade_angle = family.off_guard_angle + sway
	if fighter.state == FighterState.State.BLOCKING and solver.guard.active:
		_place_guard_blades(solver, pose)
		return
	if not fighter.is_attacking() or fighter.move == null or off_free:
		return
	var move: MoveData = fighter.move
	match move.blade_hand:
		MoveData.BladeHand.OFF:
			_strike_with_off(solver, pose)
		MoveData.BladeHand.BOTH:
			_strike_with_both(solver, fighter, pose, move)
		MoveData.BladeHand.CROSS:
			_strike_crossed(solver, fighter, pose, move)
		MoveData.BladeHand.FOLLOW:
			_strike_then_follow(solver, fighter, pose, move)
		_:
			_sway_off_blade(solver, fighter, pose, move)


func choose_guard_hand(solver: PoseSolver, move: MoveData) -> void:
	if move.get_instance_id() == solver.guard_threat_id:
		return
	solver.guard_threat_id = move.get_instance_id()
	solver.guard_hand = _guard_hand_for(solver, move)


func _guard_hand_for(solver: PoseSolver, move: MoveData) -> PoseSolver.GuardHand:
	if move.is_heavy():
		return PoseSolver.GuardHand.BOTH
	match solver.family.block_light_guard:
		MotionFamily.LightGuard.OFF:
			return PoseSolver.GuardHand.OFF
		MotionFamily.LightGuard.ALTERNATE:
			return PoseSolver.GuardHand.OFF if solver.block_line == MoveData.Cut.RISING or solver.guard_blows % 2 == 1 else PoseSolver.GuardHand.MAIN
	return PoseSolver.GuardHand.MAIN


func _sway_off_blade(solver: PoseSolver, fighter: FighterState, pose: RigPose, move: MoveData) -> void:
	var swing: float = PoseSolver.move_progress(fighter, move) if fighter.move_phase == FighterState.Phase.ACTIVE else 0.0
	pose.off_hand += Vector2(-OFF_SWAY * swing, OFF_SWAY * 0.5 * swing)
	pose.off_blade_angle = solver.family.off_guard_angle + OFF_SWING * swing


func _strike_with_off(solver: PoseSolver, pose: RigPose) -> void:
	pose.off_hand = pose.grip + Vector2(-2.0, 4.0)
	pose.off_blade_angle = pose.blade_angle
	pose.off_trail = pose.trail
	pose.grip = solver.rest_grip + pose.pelvis + Vector2(-OFF_SWAY, -OFF_SWAY)
	pose.blade_angle = solver.rest_angle - OFF_SWING * 0.5
	pose.trail = false


func _strike_with_both(solver: PoseSolver, fighter: FighterState, pose: RigPose, move: MoveData) -> void:
	var family: MotionFamily = solver.family
	var weight: float = _strike_weight(family, fighter, move)
	var sweep: float = signf(move.blade_angle_strike - move.blade_angle_windup)
	pose.off_hand = pose.off_hand.lerp(pose.grip + family.both_hand_offset, weight)
	pose.off_blade_angle = _blend_angle(pose.off_blade_angle, pose.blade_angle - sweep * family.both_blade_lag, weight)
	pose.off_trail = pose.trail


func _strike_crossed(solver: PoseSolver, fighter: FighterState, pose: RigPose, move: MoveData) -> void:
	var family: MotionFamily = solver.family
	var weight: float = _strike_weight(family, fighter, move)
	var mirrored_height: float = 2.0 * (pose.pelvis.y + family.cross_height) - pose.grip.y
	pose.off_hand = pose.off_hand.lerp(Vector2(pose.grip.x + family.both_hand_offset.x, mirrored_height), weight)
	pose.off_blade_angle = _blend_angle(pose.off_blade_angle, -pose.blade_angle, weight)
	pose.off_trail = pose.trail


func _strike_then_follow(solver: PoseSolver, fighter: FighterState, pose: RigPose, move: MoveData) -> void:
	if fighter.move_phase != FighterState.Phase.RECOVERY:
		_sway_off_blade(solver, fighter, pose, move)
		return
	var family: MotionFamily = solver.family
	var beat: float = PoseSolver.move_progress(fighter, move) / family.off_follow_share
	if beat >= 1.0:
		return
	var reach: float = sin(beat * PI)
	pose.off_hand = pose.off_hand.lerp(pose.pelvis + family.off_follow_hand, reach)
	var cut: float = lerpf(family.off_follow_angles.x, family.off_follow_angles.y, beat)
	pose.off_blade_angle = _blend_angle(pose.off_blade_angle, cut, reach)
	pose.off_trail = reach > 0.25


func _strike_weight(family: MotionFamily, fighter: FighterState, move: MoveData) -> float:
	match fighter.move_phase:
		FighterState.Phase.STARTUP:
			return smoothstep(0.0, 0.7, PoseSolver.move_progress(fighter, move))
		FighterState.Phase.RECOVERY:
			return 1.0 - smoothstep(family.recover_share * 0.6, 1.0, PoseSolver.move_progress(fighter, move))
	return 1.0


func _place_guard_blades(solver: PoseSolver, pose: RigPose) -> void:
	var guard: GuardTracker = solver.guard
	var step: float = 1.0 - exp(-solver.family.block_frequency * guard.delta)
	var aimed: bool = guard.has_live
	solver.guard_off_weight = lerpf(solver.guard_off_weight, 1.0 if solver.guard_hand == PoseSolver.GuardHand.OFF and aimed else 0.0, step)
	solver.guard_cross_weight = lerpf(solver.guard_cross_weight, 1.0 if solver.guard_hand == PoseSolver.GuardHand.BOTH else 0.0, step)
	var recoil: Vector2 = guard.spring_offset()
	if solver.guard_cross_weight > GUARD_BLEND_FLOOR:
		_cross_guard_blades(solver, pose, solver.guard_cross_weight)
	if solver.guard_off_weight > GUARD_BLEND_FLOOR:
		_guard_with_off(solver, pose, solver.guard_off_weight, recoil)


func _cross_guard_blades(solver: PoseSolver, pose: RigPose, weight: float) -> void:
	var family: MotionFamily = solver.family
	var torso: float = pose.torso_angle
	var main: Vector2 = Vector2.from_angle(deg_to_rad(pose.blade_angle) - torso)
	var weapon: WeaponData = solver.character.weapon
	var cross_point: Vector2 = (pose.grip - pose.pelvis) + main * (weapon.blade_length * family.block_blade_share + weapon.hilt_length * 0.5)
	var depth: float = _off_blade_depth(solver)
	var spread: float = deg_to_rad(family.block_cross_angle)
	var first: Vector2 = cross_point - main.rotated(spread) * depth
	var second: Vector2 = cross_point - main.rotated(-spread) * depth
	var hand: Vector2 = _within_off_reach(solver, first if first.x < second.x else second)
	pose.off_hand = pose.off_hand.lerp(pose.pelvis + hand, weight)
	pose.off_blade_angle = _blend_angle(pose.off_blade_angle, rad_to_deg((cross_point - hand).angle() + torso), weight)


func _guard_with_off(solver: PoseSolver, pose: RigPose, weight: float, recoil: Vector2) -> void:
	var guard: GuardTracker = solver.guard
	var hand: Vector2 = _within_off_reach(solver, guard.in_envelope(guard.intercept - guard.upright * _off_blade_depth(solver)))
	pose.off_hand = pose.off_hand.lerp(pose.pelvis + hand + recoil, weight)
	var angle: float = (guard.intercept - hand).angle() + pose.torso_angle
	pose.off_blade_angle = _blend_angle(pose.off_blade_angle, rad_to_deg(angle), weight)
	var rest: Vector2 = pose.pelvis + solver.rest_grip + solver.family.block_grip_offset + recoil
	pose.grip = pose.grip.lerp(rest, weight)
	pose.blade_angle = _blend_angle(pose.blade_angle, solver.rest_angle + solver.family.block_angle_offset, weight)


func _off_blade_depth(solver: PoseSolver) -> float:
	return solver.character.weapon.second_blade_length * solver.family.block_blade_share + profile.second_hilt * 0.5


func _within_off_reach(solver: PoseSolver, hand: Vector2) -> Vector2:
	var character: CharacterData = solver.character
	var art: FighterArt = character.art
	var shoulder: Vector2 = Vector2.UP * art.dim("torso_length") + FighterAnatomy.of(character.anatomy).shoulder_back_fallback
	var radius: float = (art.dim("upper_arm") + art.dim("forearm")) * solver.family.arm_reach
	return shoulder + (hand - shoulder).limit_length(radius)


func _blend_angle(from: float, to: float, weight: float) -> float:
	return rad_to_deg(lerp_angle(deg_to_rad(from), deg_to_rad(to), weight))
