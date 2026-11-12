class_name SoundBank
extends Resource

@export var sounds: Dictionary = {}
@export var variants: Dictionary = {}


func stream(id: StringName) -> AudioStream:
	return sounds.get(id)


func variant_count(id: StringName) -> int:
	var extra: Array = variants.get(id, [])
	return extra.size() + 1


func pick(id: StringName, roll: int) -> AudioStream:
	var extra: Array = variants.get(id, [])
	var index: int = posmod(roll, extra.size() + 1)
	return stream(id) if index == 0 else extra[index - 1]
