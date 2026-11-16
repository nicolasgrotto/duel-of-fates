extends WeaponPoseStrategy


func fits_guard_grip() -> bool:
	return false


func place_off_hand(_solver: PoseSolver, _fighter: FighterState, pose: RigPose, direction: Vector2) -> void:
	pose.hand_spacing = profile.hand_spacing
	pose.off_hand = pose.grip - direction * pose.hand_spacing
