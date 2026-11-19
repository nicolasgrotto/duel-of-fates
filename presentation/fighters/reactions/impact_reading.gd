class_name ImpactReading
extends RefCounted

var kind: ImpactKind
var heavy: bool = false
var line: MoveData.Cut = MoveData.Cut.ARC
var behind: bool = false
var sustained: bool = false
var toward: bool = false
var low: bool = false
var event_type: CombatEvent.Type = CombatEvent.Type.HIT
var tick: int = -1


func clear() -> void:
	kind = null
	heavy = false
	line = MoveData.Cut.ARC
	behind = false
	sustained = false
	toward = false
	low = false
	tick = -1


func id() -> StringName:
	return kind.id if kind != null else &"-"
