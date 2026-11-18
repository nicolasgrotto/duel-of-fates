class_name SagaChoice
extends Resource

@export var options: Array[SagaOption] = []


func find(id: StringName) -> SagaOption:
	for option in options:
		if option.id == id:
			return option
	return null
