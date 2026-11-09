class_name MenuBackdrop
extends Control

const UPSCALE_SHADER: Shader = preload("res://presentation/camera/pixel_upscale.gdshader")
const PALETTE: UiPalette = preload("res://ui/palette.tres")
const LAYERS: Array[Texture2D] = [preload("res://assets/ui/menu/sky.png"), preload("res://assets/ui/menu/nebula.png"), preload("res://assets/ui/menu/stars.png")]
const DRIFT: PackedFloat32Array = [3.0, 10.0, 22.0]
const DRIFT_SPEED: float = 0.045
const GRID_HEIGHT: int = 360
const TWINKLES: int = 26
const TWINKLE_STEPS: int = 3
const TWINKLE_ALPHA: float = 0.55
const REDUCED_TWINKLES: int = 10

var reduced: bool = false

var _viewport: SubViewport
var _display: TextureRect
var _layers: Array[Sprite2D] = []
var _twinkle: Node2D
var _time: float = 0.0
var _points: PackedVector2Array = []
var _phases: PackedFloat32Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_viewport = SubViewport.new()
	_viewport.transparent_bg = false
	_viewport.snap_2d_transforms_to_pixel = true
	_viewport.snap_2d_vertices_to_pixel = true
	_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_viewport)
	for texture in LAYERS:
		var layer: Sprite2D = Sprite2D.new()
		layer.texture = texture
		layer.centered = true
		_viewport.add_child(layer)
		_layers.append(layer)
	_twinkle = Node2D.new()
	_twinkle.draw.connect(_draw_twinkles)
	_viewport.add_child(_twinkle)
	_display = TextureRect.new()
	_display.texture = _viewport.get_texture()
	_display.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var upscale: ShaderMaterial = ShaderMaterial.new()
	upscale.shader = UPSCALE_SHADER
	_display.material = upscale
	_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_display.stretch_mode = TextureRect.STRETCH_SCALE
	_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_display)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	for i in TWINKLES:
		_points.append(Vector2(rng.randf(), rng.randf()))
		_phases.append(rng.randf_range(0.0, TAU))


func _process(delta: float) -> void:
	if not reduced:
		_time += delta
	var screen: Vector2 = get_viewport_rect().size
	var grid: Vector2i = Vector2i(ceili(GRID_HEIGHT * screen.x / maxf(screen.y, 1.0)), GRID_HEIGHT)
	if _viewport.size != grid:
		_viewport.size = grid
	_display.size = screen
	var center: Vector2 = Vector2(grid) * 0.5
	for i in _layers.size():
		var drift: Vector2 = Vector2(sin(_time * DRIFT_SPEED + i), cos(_time * DRIFT_SPEED * 0.7 + i) * 0.5) * DRIFT[i]
		_layers[i].position = (center + drift).round()
	_twinkle.queue_redraw()


func _draw_twinkles() -> void:
	var grid: Vector2 = Vector2(_viewport.size)
	var count: int = REDUCED_TWINKLES if reduced else TWINKLES
	for i in count:
		var level: float = 1.0 if reduced else ceilf((0.5 + 0.5 * sin(_time * 0.9 + _phases[i])) * TWINKLE_STEPS) / TWINKLE_STEPS
		var tint: Color = PALETTE.text if i % 3 == 0 else PALETTE.secondary
		_twinkle.draw_rect(Rect2((_points[i] * grid).floor(), Vector2.ONE), Color(tint, TWINKLE_ALPHA * level))
