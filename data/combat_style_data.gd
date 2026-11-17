class_name CombatStyleData
extends StyleMoves

enum WeaponRow { SINGLE_TWO_HANDS, SINGLE_ONE_HAND, SINGLE_SIDEARM, DUAL, STAFF, LANCE }
enum Compatibility { UNRATED, COMPATIBLE, SPECIFIC, INCOMPATIBLE }

@export var id: StringName
@export var compatibility: Array[Compatibility] = []
@export var variants: Array[StyleVariant] = []
@export var cadence: StyleCadence
@export var light_routes: Array[ChainRoute] = []
@export var firm_guard: float = 0.0


static func row_of(weapon: WeaponData) -> WeaponRow:
	match weapon.kind:
		WeaponData.Kind.DUAL:
			return WeaponRow.DUAL
		WeaponData.Kind.STAFF:
			return WeaponRow.STAFF
		WeaponData.Kind.LANCE:
			return WeaponRow.LANCE
	if weapon.hands >= 2:
		return WeaponRow.SINGLE_TWO_HANDS
	if weapon.sidearm == WeaponData.Sidearm.BLASTER or weapon.sidearm == WeaponData.Sidearm.HILT_EMITTER:
		return WeaponRow.SINGLE_SIDEARM
	return WeaponRow.SINGLE_ONE_HAND


func compatibility_with(weapon: WeaponData) -> Compatibility:
	var row: int = row_of(weapon)
	return compatibility[row] if row < compatibility.size() else Compatibility.UNRATED


func variant_for(weapon: WeaponData) -> StyleVariant:
	var row: WeaponRow = row_of(weapon)
	for variant in variants:
		if variant.weapon_row == row:
			return variant
	return null
