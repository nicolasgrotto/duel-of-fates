class_name FinisherEntry
extends Resource

enum Staging { NONE, HOLD_FRONT, PASS_BEHIND, STEP_BACK, DASH_THROUGH }

const NAME_KEY_PREFIX: String = "FINISHER_"

@export var id: StringName
@export var requirements: FinisherRequirements
@export var staging: Staging = Staging.NONE
@export var long_ko: bool = false
@export var offered_weapons: Array[WeaponData.Kind] = []


func kind() -> Finisher.Kind:
	return Finisher.kind_of(id)


func name_key() -> String:
	return NAME_KEY_PREFIX + String(id).to_upper()


func offered_to(weapon: WeaponData.Kind) -> bool:
	return offered_weapons.has(weapon)


func is_staged() -> bool:
	return staging == Staging.HOLD_FRONT or staging == Staging.PASS_BEHIND or staging == Staging.STEP_BACK
