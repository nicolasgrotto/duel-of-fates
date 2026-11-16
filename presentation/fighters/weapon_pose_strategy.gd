class_name WeaponPoseStrategy
extends RefCounted

var profile: WeaponPoseProfile


func _init(weapon_profile: WeaponPoseProfile) -> void:
	profile = weapon_profile


func holds_two_blades() -> bool:
	return false


func fits_guard_grip() -> bool:
	return true


func place_off_hand(_solver: PoseSolver, _fighter: FighterState, _pose: RigPose, _direction: Vector2) -> void:
	pass


func place_second_blade(_solver: PoseSolver, _fighter: FighterState, _pose: RigPose, _off_free: bool) -> void:
	pass


func choose_guard_hand(_solver: PoseSolver, _move: MoveData) -> void:
	pass


func catch_throw(_pose: RigPose) -> void:
	pass


func throw_off_hand(ramp: float, swing: float) -> Vector2:
	return PoseSolver.RELAXED_HAND.lerp(PoseSolver.THROW_CATCH_HAND, ramp * swing)
