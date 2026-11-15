class_name BodyFrame
extends Resource

@export var id: StringName
@export var texture: Texture2D
@export var normal: Texture2D
@export var pivot: Vector2 = Vector2.ZERO
@export var key: PackedFloat32Array
@export var foot_drop: float = 0.0
@export var neck: Vector2 = Vector2.ZERO
@export var eye: Vector2 = Vector2.ZERO
@export var eye_visible: bool = false
@export var eye_glyph: bool = false
@export var shoulder_front: Vector2 = Vector2.ZERO
@export var shoulder_back: Vector2 = Vector2.ZERO

var _canvas: CanvasTexture


func canvas_texture() -> CanvasTexture:
	if _canvas == null:
		_canvas = CanvasTexture.new()
		_canvas.diffuse_texture = texture
		_canvas.normal_texture = normal
	return _canvas
