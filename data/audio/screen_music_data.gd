extends Resource

@export var screens: Dictionary[String, MusicData] = {}
@export var selection: Dictionary[StringName, MusicData] = {}
@export var results: Dictionary[StringName, MusicData] = {}
@export var local_music_scenes: PackedStringArray = PackedStringArray()
@export var selection_scene: String
@export var result_scene: String
@export var duel_scene: String
