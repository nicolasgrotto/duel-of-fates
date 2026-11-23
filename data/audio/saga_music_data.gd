class_name SagaMusicData
extends Resource

@export var hub: MusicData
@export var choice: MusicData
@export var epilogues: Array[MusicData] = []
@export var late_chapter: int = 7
@export_range(0.0, 1.0) var late_intensity: float = 0.625


func epilogue(path: int) -> MusicData:
	return epilogues[path] if path >= 0 and path < epilogues.size() else null
