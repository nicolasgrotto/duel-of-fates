class_name CutscenePanel
extends Resource

@export var layers: Array[Texture2D] = []
@export var parallax: PackedFloat32Array
@export var camera_from: Vector2
@export var camera_to: Vector2
@export var seconds: float = 5.0
@export var caption_key: String
@export var speaker: StringName
@export var sound: StringName
@export var title: bool = false


func depth(index: int) -> float:
	return parallax[index] if index < parallax.size() else 1.0
