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


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var outer: Rect2 = Rect2(Vector2.ZERO, size)
	draw_rect(outer, Color(PALETTE.tactical_panel, FILL_ALPHA))
	draw_rect(outer, PALETTE.tactical_line, false, 1.0)
	var corners: Array[Vector2] = [outer.position, Vector2(outer.end.x, outer.position.y), outer.end, Vector2(outer.position.x, outer.end.y)]
	for corner in corners:
		var right: bool = corner.x > outer.position.x
		var bottom: bool = corner.y > outer.position.y
		var x: float = corner.x - CORNER if right else corner.x
		var y: float = corner.y - BORDER if bottom else corner.y
		draw_rect(Rect2(x, y, CORNER, BORDER), accent)
		x = corner.x - BORDER if right else corner.x
		y = corner.y - CORNER if bottom else corner.y
		draw_rect(Rect2(x, y, BORDER, CORNER), accent)
