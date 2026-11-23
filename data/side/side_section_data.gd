extends Resource

const SideObjectiveData = preload("res://data/side/side_objective_data.gd")

enum MusicCue { TRAVERSAL, ENCOUNTER, PRESSURE, BOSS }

@export var id: StringName
@export var start_x: float = -1.0e9
@export var objective: SideObjectiveData
@export var arena: Rect2
@export var loot_position: Vector2
@export var has_loot: bool = false
@export var music_cue: MusicCue = MusicCue.TRAVERSAL
@export var music: MusicData
