class_name SagaEndingSet
extends Resource

@export var endings: Array[SagaEnding] = []
@export var fate_flag: String = "c9_fate"


func pick(path: int, flags: Dictionary) -> SagaEnding:
	for ending in endings:
		if ending.path == path and flags.has("%s=%s" % [fate_flag, ending.fate]):
			return ending
	for ending in endings:
		if ending.path == path:
			return ending
	return null
