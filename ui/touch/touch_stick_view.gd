class_name TouchStickView
extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const OUTLINE_WIDTH: float = 2.0
const ARC_POINTS: int = 64
const REST_ALPHA: float = 0.45

var data: TouchStickData
var active: bool = false
var origin: Vector2 = Vector2.ZERO
var knob: Vector2 = Vector2.ZERO
var vector: Vector2 = Vector2.ZERO
var _scale: float = 1.0
var _rest: Vector2 = Vector2.ZERO
var _zone: Rect2 = Rect2()


func setup(stick: TouchStickData, scale: float) -> void:
	data = stick
	_scale = scale
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func place(viewport_size: Vector2) -> void:
	position = Vector2.ZERO
	size = viewport_size
	_rest = viewport_size * data.rest_anchor + data.rest_offset * _scale
	_zone = Rect2(data.zone.position * viewport_size, data.zone.size * viewport_size)
	queue_redraw()


func radius() -> float:
	return data.radius * _scale


func zone() -> Rect2:
	return _zone


func begin(point: Vector2) -> void:
	active = true
	origin = point
	follow(point)


func follow(point: Vector2) -> void:
	knob = TouchStickMath.knob_position(origin, point, radius())
	vector = TouchStickMath.stick_vector(origin, point, radius(), data.deadzone)
	queue_redraw()


func finish() -> void:
	active = false
	vector = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	if not active:
		var faded: Color = PALETTE.touch_line
		faded.a *= REST_ALPHA
		draw_arc(_rest, radius(), 0.0, TAU, ARC_POINTS, faded, OUTLINE_WIDTH, true)
		return
	draw_circle(origin, radius(), PALETTE.touch_fill)
	draw_arc(origin, radius(), 0.0, TAU, ARC_POINTS, PALETTE.touch_line, OUTLINE_WIDTH, true)
	draw_circle(knob, data.knob_radius * _scale, PALETTE.touch_pressed)
	draw_arc(knob, data.knob_radius * _scale, 0.0, TAU, ARC_POINTS, PALETTE.accent, OUTLINE_WIDTH, true)
