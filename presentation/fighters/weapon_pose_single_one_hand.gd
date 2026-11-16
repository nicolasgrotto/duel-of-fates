extends WeaponPoseStrategy


func place_off_hand(solver: PoseSolver, fighter: FighterState, pose: RigPose, _direction: Vector2) -> void:
	var family: MotionFamily = solver.family
	var armed: bool = solver.character.weapon.sidearm == WeaponData.Sidearm.BLASTER
	pose.off_hand = (family.sidearm_hand if armed else family.free_hand) + pose.pelvis + Vector2(sin(solver.time * 1.1) * 1.5, 0.0)
	if fighter.state == FighterState.State.WALKING:
		pose.off_hand = (family.walk_sidearm_hand if armed else family.walk_free_hand) + pose.pelvis + Vector2(sin(solver.walk_phase) * family.sway, 0.0)
