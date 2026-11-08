class_name BodyFrame
extends Resource

@export var id: StringName
@export var texture: Texture2D
@export var normal: Texture2D
@export var pivot: Vector2 = Vector2.ZERO
@export var key: PackedFloat32Array
@export var foot_drop: float = 0.0

var _canvas: CanvasTexture


func canvas_texture() -> CanvasTexture:
	if _canvas == null:
		_canvas = CanvasTexture.new()
		_canvas.diffuse_texture = texture
		_canvas.normal_texture = normal
	return _canvas
