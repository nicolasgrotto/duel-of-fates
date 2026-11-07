class_name BladeTrail
extends RefCounted

const MAX_POINTS: int = 24
const BANDS: int = 3

var bases: PackedVector2Array = []
var tips: PackedVector2Array = []
var times: PackedFloat32Array = []
var _now: float = 0.0
var _duration: float = 0.15
var _quad: PackedVector2Array = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]
var _colors: PackedColorArray = [Color.WHITE]
var _uvs: PackedVector2Array = []


func update(now: float, duration: float, active: bool, base: Vector2, tip: Vector2) -> void:
	_now = now
	_duration = duration
	while not times.is_empty() and now - times[0] > duration:
		bases.remove_at(0)
		tips.remove_at(0)
		times.remove_at(0)
	if active:
		bases.append(base)
		tips.append(tip)
		times.append(now)
		if times.size() > MAX_POINTS:
			bases.remove_at(0)
			tips.remove_at(0)
			times.remove_at(0)


func draw_on(canvas: CanvasItem, color: Color, config: EffectsConfig) -> void:
	for i in times.size() - 1:
		var age: float = (_now - times[i]) / _duration
		var share: float = band_base(age, config)
		_quad[0] = bases[i].lerp(tips[i], share)
		_quad[1] = tips[i]
		_quad[2] = tips[i + 1]
		_quad[3] = bases[i + 1].lerp(tips[i + 1], share)
		_colors[0] = Color(color, band_alpha(age, config))
		canvas.draw_primitive(_quad, _colors, _uvs)
		if age * BANDS < 1.0:
			canvas.draw_line(tips[i], tips[i + 1], Color(color.lerp(Color.WHITE, config.trail_edge_white), config.trail_edge_alpha), config.units_per_pixel)


static func band_alpha(age: float, config: EffectsConfig) -> float:
	match _band(age):
		0:
			return config.trail_new_alpha
		1:
			return config.trail_mid_alpha
	return config.trail_old_alpha


static func band_base(age: float, config: EffectsConfig) -> float:
	match _band(age):
		0:
			return config.trail_new_base
		1:
			return config.trail_mid_base
	return config.trail_old_base


static func _band(age: float) -> int:
	return clampi(int(age * BANDS), 0, BANDS - 1)
