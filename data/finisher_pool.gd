class_name FinisherPool
extends Resource

@export var id: StringName
@export var finishers: Array[StringName] = []


func kinds() -> Array[Finisher.Kind]:
	var found: Array[Finisher.Kind] = []
	for finisher in finishers:
		found.append(Finisher.kind_of(finisher))
	return found


func has_kind(kind: Finisher.Kind) -> bool:
	return finishers.has(Finisher.id_of(kind))
