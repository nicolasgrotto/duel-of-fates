class_name ReactionIdentity
extends Resource

const PATH: String = "res://data/characters/%s/%s_reactions.tres"

@export var clips: Dictionary[StringName, ReactionClip] = {}
@export var give: float = 1.0
@export var tremor_amplitude: float = 1.0
@export var tremor_rate: float = 1.0
@export var recovery: float = 1.0
@export var turn_gain: float = 1.0


static func for_character(id: StringName) -> ReactionIdentity:
	var path: String = PATH % [id, id]
	return load(path) as ReactionIdentity if ResourceLoader.exists(path) else null
