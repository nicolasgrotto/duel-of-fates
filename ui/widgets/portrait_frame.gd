class_name PortraitFrame
extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const PIXEL: float = 3.0
const SOURCE_SIZE: float = 64.0
const BORDER: float = 3.0
const CORNER: float = 18.0
const PAD: float = 6.0
const BREATH_SECONDS: float = 2.4
const SWEEP_PERIOD: float = 4.5
const SWEEP_SECONDS: float = 0.6
const SWEEP_ALPHA: float = 0.12
const PANEL_ALPHA: float = 0.85

var reduced: bool = false
var _portrait: Texture2D
var _accent: Color = PALETTE.accent
var _time: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var side: float = SOURCE_SIZE * PIXEL + (PAD + BORDER) * 2.0
	custom_minimum_size = Vector2(side, side)
	size = custom_minimum_size


func show_portrait(texture: Texture2D, accent: Color) -> void:
	_portrait = texture
	_accent = accent
	_time = 0.0
	visible = texture != null
	queue_redraw()


func _process(delta: float) -> void:
	if not visible or reduced:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	var outer: Rect2 = Rect2(Vector2.ZERO, size)
	draw_rect(outer, Color(PALETTE.tactical_panel, PANEL_ALPHA))
	draw_rect(outer.grow(-BORDER * 0.5), PALETTE.tactical_line, false, 1.0)
	_draw_corners(outer)
	if _portrait == null:
		return
	var origin: Vector2 = Vector2(BORDER + PAD, BORDER + PAD)
	var lift: float = 0.0 if reduced or fposmod(_time, BREATH_SECONDS) < BREATH_SECONDS * 0.5 else -PIXEL
	draw_texture_rect(_portrait, Rect2(origin + Vector2(0.0, lift), Vector2.ONE * SOURCE_SIZE * PIXEL), false)
	_draw_sweep(origin)


func _draw_corners(outer: Rect2) -> void:
	for corner in [outer.position, Vector2(outer.end.x, outer.position.y), outer.end, Vector2(outer.position.x, outer.end.y)]:
		var right: bool = corner.x > outer.position.x
		var bottom: bool = corner.y > outer.position.y
		draw_rect(Rect2(corner.x - CORNER if right else corner.x, corner.y - BORDER if bottom else corner.y, CORNER, BORDER), _accent)
		draw_rect(Rect2(corner.x - BORDER if right else corner.x, corner.y - CORNER if bottom else corner.y, BORDER, CORNER), _accent)


func _draw_sweep(origin: Vector2) -> void:
	if reduced:
		return
	var progress: float = fposmod(_time, SWEEP_PERIOD) / SWEEP_SECONDS
	if progress >= 1.0:
		return
	var span: float = SOURCE_SIZE * PIXEL
	var x: float = snappedf(origin.x + progress * span, PIXEL)
	draw_rect(Rect2(Vector2(x, origin.y), Vector2(PIXEL * 4.0, span)), Color(_accent, SWEEP_ALPHA))
