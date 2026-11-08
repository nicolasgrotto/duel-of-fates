class_name TouchButtonView
extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const LABEL_TYPE: StringName = &"TouchButtonLabel"
const OUTLINE_WIDTH: float = 2.0
const ARC_POINTS: int = 48
const PAUSE_BAR: Vector2 = Vector2(0.11, 0.36)
const PAUSE_GAP: float = 0.09
const LABEL_FILL: float = 0.84

var data: TouchButtonData
var radius: float = 0.0
var pressed: bool = false:
	set(value):
		if value != pressed:
			pressed = value
			queue_redraw()
var lit: bool = false:
	set(value):
		if value != lit:
			lit = value
			queue_redraw()
var _scale: float = 1.0


func setup(button: TouchButtonData, scale: float) -> void:
	data = button
	_scale = scale
	radius = button.diameter * scale * 0.5
	size = Vector2.ONE * radius * 2.0
	mouse_filter = Control.MOUSE_FILTER_STOP


func place(viewport_size: Vector2) -> void:
	position = viewport_size * data.anchor + data.offset * _scale - size * 0.5


func center() -> Vector2:
	return position + size * 0.5


func contains(point: Vector2, slop: float) -> bool:
	return visible and point.distance_to(center()) <= radius * slop


func _draw() -> void:
	var middle: Vector2 = size * 0.5
	draw_circle(middle, radius, PALETTE.touch_pressed if pressed else PALETTE.touch_fill)
	draw_arc(middle, radius - OUTLINE_WIDTH * 0.5, 0.0, TAU, ARC_POINTS, PALETTE.accent if pressed or lit else PALETTE.touch_line, OUTLINE_WIDTH, true)
	if data.glyph == TouchButtonData.Glyph.PAUSE:
		_draw_pause(middle)
	else:
		_draw_label(middle)


func _draw_pause(middle: Vector2) -> void:
	var diameter: float = radius * 2.0
	var bar: Vector2 = PAUSE_BAR * diameter
	var gap: float = PAUSE_GAP * diameter
	draw_rect(Rect2(middle + Vector2(-gap * 0.5 - bar.x, -bar.y * 0.5), bar), PALETTE.text)
	draw_rect(Rect2(middle + Vector2(gap * 0.5, -bar.y * 0.5), bar), PALETTE.text)


func _draw_label(middle: Vector2) -> void:
	var font: Font = get_theme_font(&"font", LABEL_TYPE)
	var font_size: int = roundi(get_theme_font_size(&"font_size", LABEL_TYPE) * _scale)
	var text: String = tr(data.label_key)
	var text_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var room: float = radius * 2.0 * LABEL_FILL
	if text_size.x > room:
		font_size = floori(font_size * room / text_size.x)
		text_size = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var baseline: Vector2 = middle + Vector2(-text_size.x * 0.5, font.get_ascent(font_size) - text_size.y * 0.5)
	draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, get_theme_color(&"font_color", LABEL_TYPE))
