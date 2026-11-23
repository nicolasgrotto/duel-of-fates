class_name SagaBeat
extends Resource

enum Kind { DIALOGUE, INFILTRATION, INCURSION, SPACE, SIDE, DUEL, HUNT, CHOICE, CUTSCENE }

@export var id: StringName
@export var kind: Kind
@export var title_key: String
@export var brief_key: String
@export var brief_notes: Dictionary[String, String] = {}
@export var payload: Resource
@export var tutorial: Resource
@export var faction_look: InfiltrationFactionLook
@export var music: MusicData


func has_ground_reward() -> bool:
	return kind in [Kind.INFILTRATION, Kind.INCURSION, Kind.SIDE, Kind.DUEL, Kind.HUNT]
