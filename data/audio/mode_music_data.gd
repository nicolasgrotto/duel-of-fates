class_name ModeMusicData
extends Resource

@export var infiltration: MusicData
@export var incursion: MusicData
@export var space: MusicData
@export var hunt: MusicData
@export var overrides: Dictionary[StringName, MusicData] = {}
@export_range(0.0, 1.0) var space_boss_floor: float = 0.7


func pick(id: StringName, fallback: MusicData) -> MusicData:
	return overrides.get(id, fallback)
