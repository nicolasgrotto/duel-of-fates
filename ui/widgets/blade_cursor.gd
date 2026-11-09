class_name BladeCursor
extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const SIZE: Vector2 = Vector2(34.0, 8.0)
const HILT: float = 8.0
const IGNITE_SECONDS: float = 0.12
const HALO_ALPHA: float = 0.25

var color: Color = PALETTE.menu_blade_a:
	set(value):
		color = value
		queue_redraw()
var reduced: bool = false
var _lit: float = 0.0
var _on: bool = false


func _init() -> void:
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func ignite(on: bool) -> void:
	_on = on
	if reduced or not on:
		_lit = 1.0 if on else 0.0
	set_process(on and _lit < 1.0)
	queue_redraw()


func _process(delta: float) -> void:
	_lit = minf(_lit + delta / IGNITE_SECONDS, 1.0)
	if _lit >= 1.0:
		set_process(false)
	queue_redraw()


func _draw() -> void:
	if not _on:
		return
	var middle: float = round(size.y * 0.5)
	draw_rect(Rect2(0.0, middle - 2.0, HILT, 4.0), PALETTE.menu_hilt)
	draw_rect(Rect2(HILT - 2.0, middle - 2.0, 2.0, 4.0), PALETTE.menu_hilt.lightened(0.3))
	var length: float = round((size.x - HILT) * _lit)
	if length <= 0.0:
		return
	draw_rect(Rect2(HILT, middle - 3.0, length, 6.0), Color(color, HALO_ALPHA))
	draw_rect(Rect2(HILT, middle - 1.0, length, 2.0), color)
	draw_rect(Rect2(HILT, middle, length, 1.0), Color.WHITE)
