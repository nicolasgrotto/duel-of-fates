class_name CutsceneData
extends Resource

@export var id: StringName
@export var panels: Array[CutscenePanel] = []
@export var music: MusicData
@export var path: int = 0
@export var fade_seconds: float = 0.35
@export var skip_hold_seconds: float = 0.6
@export var letterbox_seconds: float = 0.5
