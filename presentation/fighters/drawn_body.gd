class_name DrawnBody
extends Sprite2D

var frame_set: BodyFrameSet
var blocked: bool = false
var current: int = -1
var _parts: Array[CanvasItem] = []
var _texel: float = 1.0


func setup(frames: BodyFrameSet, texel_size: float, body_material: Material, parts: Array[CanvasItem]) -> void:
	frame_set = frames
	_texel = texel_size
	_parts = parts
	material = body_material
	centered = false
	scale = Vector2.ONE * texel_size
	visible = false


func update_pose(bones: Dictionary) -> void:
	var pick: int = -1 if blocked else frame_set.nearest(BodyFrameSet.key_from(bones), current)
	if pick != current:
		current = pick
		if pick >= 0:
			var frame: BodyFrame = frame_set.frames[pick]
			texture = frame.canvas_texture()
			offset = -frame.pivot
	visible = pick >= 0
	position = (bones["pelvis"] as Bone2D).position
	for part in _parts:
		part.visible = pick < 0 and not part.has_meta(&"severed")


func showing() -> bool:
	return visible
