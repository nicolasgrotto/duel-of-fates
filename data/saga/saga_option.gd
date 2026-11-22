class_name SagaOption
extends Resource

@export var id: StringName
@export var title_key: String
@export var response_key: String
@export var requires: PackedStringArray


func available(flags: Dictionary) -> bool:
	for flag in requires:
		if not flags.has(flag):
			return false
	return true
