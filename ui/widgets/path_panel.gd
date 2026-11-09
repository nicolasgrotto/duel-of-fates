class_name PathPanel
extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const BORDER: float = 2.0
const CORNER: float = 28.0
const FILL_ALPHA: float = 0.55

var accent: Color = PALETTE.accent:
	set(value):
		accent = value
		queue_redraw()
var fill_alpha: float = FILL_ALPHA
var outline: bool = true
var corner: float = CORNER


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var outer: Rect2 = Rect2(Vector2.ZERO, size)
	if fill_alpha > 0.0:
		draw_rect(outer, Color(PALETTE.tactical_panel, fill_alpha))
	if outline:
		draw_rect(outer, PALETTE.tactical_line, false, 1.0)
	var points: Array[Vector2] = [outer.position, Vector2(outer.end.x, outer.position.y), outer.end, Vector2(outer.position.x, outer.end.y)]
	var arm: float = minf(corner, size.y * 0.5)
	for point in points:
		var right: bool = point.x > outer.position.x
		var bottom: bool = point.y > outer.position.y
		draw_rect(Rect2(point.x - corner if right else point.x, point.y - BORDER if bottom else point.y, corner, BORDER), accent)
		draw_rect(Rect2(point.x - BORDER if right else point.x, point.y - arm if bottom else point.y, BORDER, arm), accent)
