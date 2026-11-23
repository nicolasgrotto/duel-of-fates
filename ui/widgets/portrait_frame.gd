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
var pixel: float = PIXEL
var _portrait: Texture2D
var _content: Control
var _overlay: Control
var _accent: Color = PALETTE.accent
var _time: float = 0.0


func _init(pixel_scale: float = PIXEL) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pixel = pixel_scale
	var side: float = SOURCE_SIZE * pixel + (PAD + BORDER) * 2.0
	custom_minimum_size = Vector2(side, side)
	size = custom_minimum_size


func show_content(content: Control, accent: Color) -> void:
	if _content == null:
		_content = content
		_content.position = _origin()
		_content.size = Vector2.ONE * SOURCE_SIZE * pixel
		add_child(_content)
		_overlay = Control.new()
		_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_overlay.draw.connect(_draw_overlay)
		add_child(_overlay)
	_accent = accent
	_time = 0.0
	visible = true
	queue_redraw()
	_overlay.queue_redraw()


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
	if _content != null:
		_content.position = _origin() + Vector2(0.0, _lift())
		_overlay.queue_redraw()


func _draw() -> void:
	var outer: Rect2 = Rect2(Vector2.ZERO, size)
	draw_rect(outer, Color(PALETTE.tactical_panel, PANEL_ALPHA))
	draw_rect(outer.grow(-BORDER * 0.5), PALETTE.tactical_line, false, 1.0)
	_draw_corners(outer)
	if _portrait == null:
		return
	var origin: Vector2 = _origin()
	draw_texture_rect(_portrait, Rect2(origin + Vector2(0.0, _lift()), Vector2.ONE * SOURCE_SIZE * pixel), false)
	_draw_sweep(self, origin)


func _draw_overlay() -> void:
	_draw_sweep(_overlay, _origin())


func _origin() -> Vector2:
	return Vector2(BORDER + PAD, BORDER + PAD)


func _lift() -> float:
	return 0.0 if reduced or fposmod(_time, BREATH_SECONDS) < BREATH_SECONDS * 0.5 else -pixel


func _draw_corners(outer: Rect2) -> void:
	for corner in [outer.position, Vector2(outer.end.x, outer.position.y), outer.end, Vector2(outer.position.x, outer.end.y)]:
		var right: bool = corner.x > outer.position.x
		var bottom: bool = corner.y > outer.position.y
		draw_rect(Rect2(corner.x - CORNER if right else corner.x, corner.y - BORDER if bottom else corner.y, CORNER, BORDER), _accent)
		draw_rect(Rect2(corner.x - BORDER if right else corner.x, corner.y - CORNER if bottom else corner.y, BORDER, CORNER), _accent)


func _draw_sweep(canvas: CanvasItem, origin: Vector2) -> void:
	if reduced:
		return
	var progress: float = fposmod(_time, SWEEP_PERIOD) / SWEEP_SECONDS
	if progress >= 1.0:
		return
	var span: float = SOURCE_SIZE * pixel
	var x: float = snappedf(origin.x + progress * span, pixel)
	canvas.draw_rect(Rect2(Vector2(x, origin.y), Vector2(pixel * 4.0, span)), Color(_accent, SWEEP_ALPHA))
