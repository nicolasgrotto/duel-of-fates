class_name DrawnBody
extends Sprite2D

var frame_set: BodyFrameSet
var blocked: bool = false
var neck_cut: bool = false
var current: int = -1
var _parts: Array[CanvasItem] = []
var _texel: float = 1.0
var _body_scale: float = 1.0
var _held: float = 0.0
var _left_frame: bool = false


func setup(frames: BodyFrameSet, texel_size: float, body_material: Material, parts: Array[CanvasItem], body_scale: float = 1.0) -> void:
	frame_set = frames
	_texel = texel_size
	_body_scale = body_scale
	_parts = parts
	material = body_material
	centered = false
	scale = Vector2.ONE * frame_texel()
	visible = false


func update_pose(bones: Dictionary, delta: float = 0.0, category: StringName = &"", reserve: StringName = &"") -> void:
	_held += delta
	var key: PackedFloat32Array = BodyFrameSet.key_from(bones)
	var pick: int = -1 if blocked else frame_set.nearest(key, current, category, reserve)
	if pick >= 0 and pick != current and _held < frame_set.min_hold_seconds and (frame_set.accepts(current, key, category, reserve) or (current < 0 and _left_frame)):
		pick = current
	if pick != current:
		_left_frame = pick < 0 and not blocked
		current = pick
		_held = 0.0
		if pick >= 0:
			var frame: BodyFrame = frame_set.frames[pick]
			texture = frame.canvas_texture()
			offset = -frame.pivot
	visible = pick >= 0
	var pelvis: Vector2 = (bones["pelvis"] as Bone2D).position
	position = pelvis + Vector2(0.0, _foot_shift(bones, pelvis) * frame_texel())
	if neck_cut and visible:
		_cut_at_neck(bones)


func _cut_at_neck(bones: Dictionary) -> void:
	var neck: Vector2 = (bones["head"] as Node2D).global_position
	var down: Vector2 = ((bones["pelvis"] as Node2D).global_position - neck).normalized()
	var shader: ShaderMaterial = material as ShaderMaterial
	shader.set_shader_parameter(&"clip2_enabled", true)
	shader.set_shader_parameter(&"clip2_point", neck)
	shader.set_shader_parameter(&"clip2_normal", down)


func _foot_shift(bones: Dictionary, pelvis: Vector2) -> float:
	if current < 0:
		return 0.0
	var ankle: float = maxf((bones["boot_front"] as Node2D).position.y, (bones["boot_back"] as Node2D).position.y)
	var live: float = (ankle - pelvis.y) / frame_texel()
	return clampf(live - frame_set.frames[current].foot_drop, -frame_set.foot_follow_limit, frame_set.foot_follow_limit)


func follow(other: DrawnBody) -> void:
	blocked = other.blocked
	current = other.current
	_held = other._held
	_left_frame = other._left_frame
	visible = other.visible
	position = other.position
	if current >= 0:
		var frame: BodyFrame = frame_set.frames[current]
		texture = frame.canvas_texture()
		offset = -frame.pivot


func anchor_point(anchor: Vector2) -> Vector2:
	return position + (anchor - frame_set.frames[current].pivot) * frame_texel()


func anchor(name: StringName) -> Vector2:
	return anchor_point(frame_set.frames[current].get(name))


func frame_texel() -> float:
	return _texel / _body_scale


func showing() -> bool:
	return visible
