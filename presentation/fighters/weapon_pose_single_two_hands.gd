extends WeaponPoseStrategy


func place_off_hand(solver: PoseSolver, _fighter: FighterState, pose: RigPose, direction: Vector2) -> void:
	var spacing: float = solver.family.back_hand_spacing
	pose.hand_spacing = minf(spacing, solver.character.weapon.hilt_length * 0.5)
	pose.off_hand = pose.grip - direction * spacing
