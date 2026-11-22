class_name SagaEnding
extends Resource

@export var id: StringName
@export var path: int = 0
@export var fate: StringName
@export var title_key: String
@export var lines: PackedStringArray
@export var conditions: PackedStringArray


func to_ending(flags: Dictionary) -> EndingData:
	var ending: EndingData = EndingData.new()
	ending.id = id
	ending.title_key = title_key
	for index in lines.size():
		var condition: String = conditions[index] if index < conditions.size() else ""
		if condition.is_empty() or flags.has(condition):
			ending.lines.append(lines[index])
	return ending
