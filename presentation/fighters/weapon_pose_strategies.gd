class_name WeaponPoseStrategies
extends RefCounted

const BY_PROFILE: Dictionary = {
	"single_1h": preload("res://presentation/fighters/weapon_pose_single_one_hand.gd"),
	"single_2h": preload("res://presentation/fighters/weapon_pose_single_two_hands.gd"),
	"dual": preload("res://presentation/fighters/weapon_pose_dual.gd"),
	"staff": preload("res://presentation/fighters/weapon_pose_haft.gd"),
	"lance": preload("res://presentation/fighters/weapon_pose_haft.gd"),
}


static func for_weapon(weapon: WeaponData) -> WeaponPoseStrategy:
	var key: String = WeaponPoseProfile.key_for(weapon)
	return BY_PROFILE[key].new(WeaponPoseProfile.for_key(key))
