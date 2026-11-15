class_name BladeView
extends Node2D

enum Layer { WIDE, OUTER, INNER, COLOR, CORE }

const DEFAULT_CONFIG: EffectsConfig = preload("res://data/balance/effects_config.tres")
const THINNEST: float = 0.6
const OUTER_WIDTH: float = 11.0
const TIP_WIDTH: float = 0.35
const FLARE_GROWTH: float = 3.0
const TREMBLE_MIN: float = 0.3
const TREMBLE_REDUCED: float = 0.65
const FLICKER_SECOND_RATE: float = 1.73
const FLICKER_MAIN_SHARE: float = 0.6
const FLICKER_SECOND_SHARE: float = 0.4
const REFLECTION_ALPHA: float = 0.16
const REFLECTION_WIDTH: float = 3.2
const REFLECTION_SQUASH: float = 0.16
const EYE_RADIUS: float = 1.4
const EYE_HALO: float = 5.0
const EYE_HALO_ALPHA: float = 0.25
const GLINT_SIZE: float = 9.0
const GLINT_CORE: float = 2.0
const EMITTER_ALPHA: float = 0.9
const LAYER_STEP: float = 2.0

var config: EffectsConfig = DEFAULT_CONFIG
var color: Color = Color.WHITE
var second_color: Color = Color.WHITE
var own_second_color: bool = false
var width_scale: float = 1.0
var length_ratio: float = 0.0
var second_ratio: float = 1.0
var tremble: bool = false
var flare: float = 0.0
var trail_duration: float = 0.15
var glint: float = 0.0
var glint_duration: float = 0.2
var reflect: bool = false
var reduced: bool = false
var wide_halo: bool = true
var flicker: float = 1.0
var eyes_visible: bool = false
var eyes_position: Vector2 = Vector2.ZERO
var eyes_halo: bool = true
var eyes_painted: bool = false
var eyes_color: Color = Color("#ffb22e")
var eyes_core: Color = Color("#e2321e")

var _blades: Array[PackedVector2Array] = [PackedVector2Array([Vector2.ZERO, Vector2.ZERO]), PackedVector2Array([Vector2.ZERO, Vector2.ZERO])]
var _blade_count: int = 0
var _trails: Array[BladeTrail] = [BladeTrail.new(), BladeTrail.new()]
var _trail_active: Array[bool] = [false, false]
var _time: float = 0.0
var _flicker_wave: float = 0.0
var _beam: PackedVector2Array = PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])


func _ready() -> void:
	var additive: CanvasItemMaterial = CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = additive


func set_blades(geometry: WeaponPose, main_trail: bool, second_trail: bool) -> void:
	_blade_count = 2 if geometry.has_second and geometry.second_length > 0.0 else 1
	_blades[0][0] = geometry.blade_base
	_blades[0][1] = geometry.blade_base + geometry.blade_direction * geometry.blade_length * length_ratio
	if _blade_count == 2:
		_blades[1][0] = geometry.second_base
		_blades[1][1] = geometry.second_base + geometry.second_direction * geometry.second_length * length_ratio * second_ratio
	_trail_active[0] = main_trail
	_trail_active[1] = second_trail


func point_along(weight: float) -> Vector2:
	return _blades[0][0].lerp(_blades[0][1], weight)


func center() -> Vector2:
	return _blades[0][0].lerp(_blades[0][1], 0.5)


func has_second_blade() -> bool:
	return _blade_count == 2


func second_center() -> Vector2:
	return _blades[1][0].lerp(_blades[1][1], 0.5)


func second_tint() -> Color:
	return _tint(1)


func advance_flicker(delta: float) -> void:
	_time += delta
	if reduced:
		flicker = 1.0
		_flicker_wave = 0.0
		return
	var phase: float = _time * config.blade_flicker_speed
	_flicker_wave = sin(phase) * FLICKER_MAIN_SHARE + sin(phase * FLICKER_SECOND_RATE) * FLICKER_SECOND_SHARE
	flicker = 1.0 + config.blade_flicker_amount * _flicker_wave


func light_flicker() -> float:
	return 1.0 + config.blade_light_flicker * _flicker_wave


func halo_scale() -> float:
	return flicker * (config.reduced_glow_scale if reduced else 1.0)


func draws_eye_halo() -> bool:
	return eyes_visible and eyes_halo


func draws_eye_core() -> bool:
	return eyes_visible and not eyes_painted


func _process(delta: float) -> void:
	advance_flicker(delta)
	flare = maxf(flare - delta, 0.0)
	glint = maxf(glint - delta, 0.0)
	for i in _blade_count:
		_trails[i].update(_time, trail_duration, _trail_active[i] and length_ratio > 0.0, _blades[i][0], _blades[i][1])
	queue_redraw()


func _draw() -> void:
	if draws_eye_halo():
		draw_circle(eyes_position, EYE_HALO, Color(eyes_color, EYE_HALO_ALPHA))
	if draws_eye_core():
		draw_circle(eyes_position, EYE_RADIUS, eyes_core.lerp(eyes_color, 0.5))
	if length_ratio <= 0.0:
		return
	for i in _blade_count:
		_trails[i].draw_on(self, _tint(i), config)
	for i in _blade_count:
		_draw_blade(_blades[i][0], _blades[i][1], _tint(i))
		if reflect:
			_draw_reflection(_blades[i][0], _blades[i][1], _tint(i))
	if glint > 0.0:
		_draw_glint(_blades[0][1])


func _tint(blade_index: int) -> Color:
	return second_color if blade_index == 1 and own_second_color else color


func _draw_glint(at: Vector2) -> void:
	var size: float = GLINT_SIZE * sin(glint / glint_duration * PI)
	draw_line(at - Vector2(size, 0.0), at + Vector2(size, 0.0), color, GLINT_CORE)
	draw_line(at - Vector2(0.0, size), at + Vector2(0.0, size), color, GLINT_CORE)
	draw_rect(Rect2(at - Vector2.ONE * GLINT_CORE, Vector2.ONE * GLINT_CORE * 2.0), Color.WHITE)


func _draw_blade(base: Vector2, tip: Vector2, tint: Color) -> void:
	var grid: float = config.units_per_pixel
	var alpha: float = halo_scale() * _tremble_scale()
	var boost: float = 1.0 + flare * FLARE_GROWTH
	var thickness: float = maxf(width_scale, THINNEST)
	if wide_halo:
		_pixel_beam(base, tip, stacked_pixels(config, thickness, boost, Layer.WIDE), Color(tint, config.blade_halo_wide_alpha * alpha * boost), 0)
	_pixel_beam(base, tip, stacked_pixels(config, thickness, boost, Layer.OUTER), Color(tint, config.blade_halo_outer_alpha * alpha * boost), 0)
	_pixel_beam(base, tip, stacked_pixels(config, thickness, boost, Layer.INNER), Color(tint, config.blade_halo_inner_alpha * alpha * boost), 1)
	_pixel_beam(base, tip, stacked_pixels(config, thickness, boost, Layer.COLOR), Color(tint, config.blade_color_alpha), 1)
	_pixel_beam(base, tip, stacked_pixels(config, thickness, boost, Layer.CORE), Color.WHITE, 2)
	var cell: Vector2 = Vector2(grid, grid)
	draw_rect(Rect2(base.snapped(cell) - cell, cell * 2.0), Color(Color.WHITE, EMITTER_ALPHA))


func _tremble_scale() -> float:
	if not tremble:
		return 1.0
	return TREMBLE_REDUCED if reduced else randf_range(TREMBLE_MIN, 1.0)


func _pixel_beam(base: Vector2, tip: Vector2, pixels: float, tint: Color, taper: int) -> void:
	var grid: float = config.units_per_pixel
	var span: Vector2 = tip - base
	var length: float = span.length()
	if length < grid:
		return
	var direction: Vector2 = span / length
	var side: Vector2 = direction.orthogonal() * pixels * grid * 0.5
	var shoulder: Vector2 = base + direction * maxf(length - taper * grid * 2.0, 0.0)
	var point: Vector2 = side * TIP_WIDTH
	_beam[0] = base - side
	_beam[1] = shoulder - side
	_beam[2] = tip - point
	_beam[3] = tip + point
	_beam[4] = shoulder + side
	_beam[5] = base + side
	draw_colored_polygon(_beam, tint)


static func layer_pixels(units: float, grid: float) -> float:
	var whole: int = maxi(int(round(units / grid)), 1)
	return float(whole if whole % 2 == 1 else whole + 1)


static func layer_units(effects: EffectsConfig, layer: Layer) -> float:
	match layer:
		Layer.WIDE:
			return effects.blade_halo_wide_width
		Layer.OUTER:
			return effects.blade_halo_outer_width
		Layer.INNER:
			return effects.blade_halo_inner_width
		Layer.COLOR:
			return effects.blade_color_width
	return effects.blade_core_width


static func stacked_pixels(effects: EffectsConfig, thickness: float, boost: float, layer: Layer) -> float:
	var outer: float = INF
	var pixels: float = 1.0
	for index in layer + 1:
		var growth: float = boost if index <= Layer.INNER else 1.0
		pixels = maxf(minf(layer_pixels(layer_units(effects, index) * thickness * growth, effects.units_per_pixel), outer - LAYER_STEP), 1.0)
		outer = pixels
	return pixels


func _draw_reflection(base: Vector2, tip: Vector2, tint: Color) -> void:
	var mirrored_base: Vector2 = Vector2(base.x, -base.y * REFLECTION_SQUASH)
	var mirrored_tip: Vector2 = Vector2(tip.x, -tip.y * REFLECTION_SQUASH)
	draw_line(mirrored_base, mirrored_tip, Color(tint, REFLECTION_ALPHA), OUTER_WIDTH * width_scale)
	draw_line(mirrored_base, mirrored_tip, Color(tint, REFLECTION_ALPHA * 1.5), REFLECTION_WIDTH * width_scale)
