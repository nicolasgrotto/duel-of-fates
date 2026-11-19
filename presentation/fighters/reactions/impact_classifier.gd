class_name ImpactClassifier
extends RefCounted


static func classify(table: ImpactTable, event: CombatEvent, viewer: int, behind: bool, tick: int, reading: ImpactReading) -> bool:
	if not table.reacts(event, viewer):
		return false
	var kind: ImpactKind = table.kind_for(event)
	if kind == null:
		return false
	reading.kind = kind
	reading.heavy = event.heavy
	reading.line = event.move.cut if event.move != null else MoveData.Cut.ARC
	reading.behind = behind
	reading.sustained = kind.sustained
	reading.toward = table.toward(event)
	reading.low = table.low(event)
	reading.event_type = event.type
	reading.tick = tick
	return true
