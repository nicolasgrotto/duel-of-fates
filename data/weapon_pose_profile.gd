class_name WeaponPoseProfile
extends Resource

const PATH: String = "res://data/weapon_poses/%s.tres"
const DUAL_KEY: String = "dual"

static var _loaded: Dictionary = {}

@export var id: StringName
@export var kind: WeaponData.Kind = WeaponData.Kind.SINGLE
@export var hands: int = 2
@export var hilt_behind: float = 0.5
@export var second_hilt: float = 0.0
@export var hand_spacing: float = 0.0
@export var back_hand_min: float = 0.0
@export var back_hand_max: float = 0.0


static func key_for(weapon: WeaponData) -> String:
	match weapon.kind:
		WeaponData.Kind.DUAL:
			return DUAL_KEY
		WeaponData.Kind.LANCE:
			return "lance"
		WeaponData.Kind.STAFF:
			return "staff"
	return "single_1h" if weapon.hands <= 1 else "single_2h"


static func for_key(key: String) -> WeaponPoseProfile:
	if not _loaded.has(key):
		_loaded[key] = load(PATH % key)
	return _loaded[key]


static func for_weapon(weapon: WeaponData) -> WeaponPoseProfile:
	return for_key(key_for(weapon))


static func dual() -> WeaponPoseProfile:
	return for_key(DUAL_KEY)


func holds_back_hand(spacing: float) -> bool:
	return spacing >= back_hand_min and spacing <= back_hand_max
