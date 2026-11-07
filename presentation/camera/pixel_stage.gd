class_name PixelStage
extends Node

const UPSCALE_SHADER: Shader = preload("res://presentation/camera/pixel_upscale.gdshader")
const MARGIN_PIXELS: int = 2
const CAPACITY_STEP: int = 64
const INTEGER_TOLERANCE: float = 0.004

var units_per_pixel: float = 2.0
var rig: Camera2D
var viewport: SubViewport
var pixel_scale: float = 4.0
var snap_to_screen: bool = false
var screen_scale: float = 1.0

var _camera: Camera2D
var _layer: CanvasLayer
var _display: TextureRect
var _sprite: Sprite2D


func _init(grid_units_per_pixel: float) -> void:
	units_per_pixel = grid_units_per_pixel
	viewport = SubViewport.new()
	viewport.snap_2d_transforms_to_pixel = true
	viewport.snap_2d_vertices_to_pixel = true
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.size = Vector2i(480, 270)
	add_child(viewport)
	_camera = Camera2D.new()
	_camera.zoom = Vector2.ONE / units_per_pixel
	viewport.add_child(_camera)
	_layer = CanvasLayer.new()
	_layer.layer = 0
	add_child(_layer)
	_display = TextureRect.new()
	_display.texture = viewport.get_texture()
	_display.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_display.stretch_mode = TextureRect.STRETCH_SCALE
	_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var upscale: ShaderMaterial = ShaderMaterial.new()
	upscale.shader = UPSCALE_SHADER
	_display.material = upscale
	_layer.add_child(_display)


func _ready() -> void:
	process_priority = 100
	_camera.make_current()
	if snap_to_screen:
		_use_sprite()


func _use_sprite() -> void:
	_sprite = Sprite2D.new()
	_sprite.texture = viewport.get_texture()
	_sprite.centered = false
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_sprite.material = _display.material
	_layer.add_child(_sprite)
	_display.queue_free()
	_display = null


func _process(_delta: float) -> void:
	if rig == null:
		return
	var screen: Vector2 = get_viewport().get_visible_rect().size
	pixel_scale = maxf(rig.zoom.x * units_per_pixel, 1.0)
	screen_scale = get_viewport().get_final_transform().x.x if snap_to_screen else 1.0
	if snap_to_screen:
		pixel_scale = _integer_when_close(pixel_scale, screen_scale)
	var grid: Vector2i = Vector2i(ceili(screen.x / pixel_scale) + MARGIN_PIXELS * 2, ceili(screen.y / pixel_scale) + MARGIN_PIXELS * 2)
	if grid.x > viewport.size.x or grid.y > viewport.size.y:
		viewport.size = _capacity_for(grid, viewport.size)
	var center: Vector2 = rig.get_screen_center_position()
	var grid_center: Vector2 = (center / units_per_pixel).round() * units_per_pixel
	_camera.position = grid_center
	var remainder: Vector2 = (center - grid_center) / units_per_pixel * pixel_scale
	var shown: Vector2 = Vector2(viewport.size) * pixel_scale
	var at: Vector2 = (screen - shown) * 0.5 - remainder
	if _sprite != null:
		_sprite.scale = Vector2(pixel_scale, pixel_scale)
		_sprite.position = (at * screen_scale).round() / screen_scale
		return
	_display.size = shown
	_display.position = at


func display_position() -> Vector2:
	return _sprite.position if _sprite != null else _display.position


func screen_pixels_per_grid_pixel() -> float:
	return pixel_scale * screen_scale


static func _integer_when_close(scale: float, to_screen: float) -> float:
	var on_screen: float = scale * to_screen
	if absf(on_screen - roundf(on_screen)) <= INTEGER_TOLERANCE * on_screen:
		return roundf(on_screen) / to_screen
	return scale


static func _capacity_for(grid: Vector2i, current: Vector2i) -> Vector2i:
	var needed: Vector2i = Vector2i(maxi(current.x, grid.x), maxi(current.y, grid.y))
	return (needed + Vector2i(CAPACITY_STEP, CAPACITY_STEP) - Vector2i.ONE) / CAPACITY_STEP * CAPACITY_STEP
