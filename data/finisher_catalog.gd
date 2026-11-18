class_name FinisherCatalog
extends Resource

@export var entries: Array[FinisherEntry] = []

var _by_id: Dictionary = {}


func find(id: StringName) -> FinisherEntry:
	if _by_id.is_empty():
		for item in entries:
			_by_id[item.id] = item
	return _by_id.get(id)


func entry(kind: Finisher.Kind) -> FinisherEntry:
	return find(Finisher.id_of(kind))


func accepts(kind: Finisher.Kind, killer: CharacterData, victim: CharacterData, move: MoveData) -> bool:
	var found: FinisherEntry = entry(kind)
	return found != null and found.requirements.accepts(killer, victim, move)


func offered_to(weapon: WeaponData.Kind) -> Array[Finisher.Kind]:
	var found: Array[Finisher.Kind] = []
	for item in entries:
		if item.offered_to(weapon):
			found.append(item.kind())
	return found


func suits_victim(kind: Finisher.Kind, victim: CharacterData) -> bool:
	var found: FinisherEntry = entry(kind)
	return found == null or found.requirements.accepts_victim(victim)


func staging(kind: Finisher.Kind) -> FinisherEntry.Staging:
	var found: FinisherEntry = entry(kind)
	return found.staging if found != null else FinisherEntry.Staging.NONE


func long_ko(kind: Finisher.Kind) -> bool:
	var found: FinisherEntry = entry(kind)
	return found != null and found.long_ko


func staged_kinds() -> Array[Finisher.Kind]:
	var found: Array[Finisher.Kind] = []
	for item in entries:
		if item.is_staged():
			found.append(item.kind())
	found.sort()
	return found
