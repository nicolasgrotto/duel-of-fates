class_name StyleMoves
extends Resource

const SLOTS: Array[StringName] = [&"light_chain", &"heavy", &"forward_heavy", &"counter", &"shove", &"aerial_light", &"aerial_heavy", &"finisher_pool", &"ai_profile"]

@export var light_chain: Array[MoveData] = []
@export var heavy: MoveData
@export var forward_heavy: MoveData
@export var counter: MoveData
@export var shove: MoveData
@export var aerial_light: MoveData
@export var aerial_heavy: MoveData
@export var finisher_pool: FinisherPool
@export var ai_profile: AiProfileData


static func is_unset(value: Variant) -> bool:
	if value is Array:
		return value.is_empty()
	return value == null


func fills(target: CharacterData) -> bool:
	for slot in SLOTS:
		if is_unset(target.get(slot)) and not is_unset(get(slot)):
			return true
	return false


func fill(target: CharacterData) -> void:
	for slot in SLOTS:
		var value: Variant = get(slot)
		if is_unset(target.get(slot)) and not is_unset(value):
			target.set(slot, value.duplicate() if value is Array else value)
