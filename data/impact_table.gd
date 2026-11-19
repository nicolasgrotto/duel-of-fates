class_name ImpactTable
extends Resource

@export var blade: ImpactKind
@export var by_event: Dictionary[CombatEvent.Type, ImpactKind] = {}
@export var by_power: Dictionary[PowerData.Kind, ImpactKind] = {}
@export var by_technique: Dictionary[MoveData.TechniqueStyle, ImpactKind] = {}
@export var by_move_id: Dictionary[StringName, ImpactKind] = {}
@export var source_reacts: Array[CombatEvent.Type] = []
@export var both_react: Array[CombatEvent.Type] = []
@export var silent_powers: Array[PowerData.Kind] = []
@export var toward_powers: Array[PowerData.Kind] = []
@export var low_powers: Array[PowerData.Kind] = []


func reacts(event: CombatEvent, viewer: int) -> bool:
	if both_react.has(event.type):
		return event.source == viewer or event.target == viewer
	if source_reacts.has(event.type):
		return event.source == viewer
	return event.target == viewer


func kind_for(event: CombatEvent) -> ImpactKind:
	match event.type:
		CombatEvent.Type.POWER_HIT:
			return by_power.get(event.power.kind) if event.power != null else null
		CombatEvent.Type.HIT:
			return _for_move(event.move) if event.move != null else by_event.get(event.type)
	return by_event.get(event.type)


func toward(event: CombatEvent) -> bool:
	return event.power != null and toward_powers.has(event.power.kind)


func low(event: CombatEvent) -> bool:
	return event.power != null and low_powers.has(event.power.kind)


func _for_move(move: MoveData) -> ImpactKind:
	if by_move_id.has(move.id):
		return by_move_id[move.id]
	if move.kind == MoveData.Kind.TECHNIQUE and by_technique.has(move.technique_style):
		return by_technique[move.technique_style]
	return blade
