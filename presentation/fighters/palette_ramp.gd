class_name PaletteRamp
extends RefCounted

const KNOTS: int = 3
const SLOTS: int = 8
const LIGHT_SCALE: float = 2.0
const MIN_SPAN: float = 0.001


static func valid(ramp: PackedColorArray) -> bool:
	return ramp.size() == KNOTS * SLOTS


static func mask(ramp: PackedColorArray) -> int:
	if not valid(ramp):
		return 0
	var bits: int = 0
	for slot in SLOTS:
		if ramp[slot * KNOTS].a > 0.0 and ramp[slot * KNOTS + 1].a > 0.0 and ramp[slot * KNOTS + 2].a > 0.0:
			bits |= 1 << slot
	return bits


static func knots(colors: PackedColorArray, ramp: PackedColorArray) -> PackedColorArray:
	var result: PackedColorArray = PackedColorArray()
	result.resize(KNOTS * SLOTS)
	if not valid(ramp):
		return result
	for slot in SLOTS:
		for knot in KNOTS:
			var ratio: Color = ramp[slot * KNOTS + knot]
			var base: Color = colors[slot]
			result[slot * KNOTS + knot] = Color(base.r * ratio.r, base.g * ratio.g, base.b * ratio.b, ratio.a)
	return result


static func shade(colors: PackedColorArray, absolute: PackedColorArray, bits: int, slot: int, red: float) -> Color:
	var base: Color = colors[slot]
	if (bits & (1 << slot)) == 0:
		return Color(base.r * red * LIGHT_SCALE, base.g * red * LIGHT_SCALE, base.b * red * LIGHT_SCALE)
	var low: Color = absolute[slot * KNOTS]
	var middle: Color = absolute[slot * KNOTS + 1]
	var high: Color = absolute[slot * KNOTS + 2]
	if red <= low.a:
		return _scaled(low, red / maxf(low.a, MIN_SPAN))
	if red <= middle.a:
		return _opaque(low.lerp(middle, (red - low.a) / maxf(middle.a - low.a, MIN_SPAN)))
	if red <= high.a:
		return _opaque(middle.lerp(high, (red - middle.a) / maxf(high.a - middle.a, MIN_SPAN)))
	return _scaled(high, red / maxf(high.a, MIN_SPAN))


static func _scaled(knot: Color, factor: float) -> Color:
	return Color(knot.r * factor, knot.g * factor, knot.b * factor)


static func _opaque(color: Color) -> Color:
	return Color(color.r, color.g, color.b)
