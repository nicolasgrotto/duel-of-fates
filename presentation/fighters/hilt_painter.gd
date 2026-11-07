class_name HiltPainter
extends RefCounted

const COLLAR_LENGTH: float = 3.0
const COLLAR_EXTRA: float = 2.0
const RING_RADIUS: float = 2.8
const RING_WIDTH: float = 1.6
const FLARE_LENGTH: float = 4.0
const FLARE_EXTRA: float = 3.0
const CROWN_REACH: float = 3.5
const PRONG_WIDTH: float = 2.0
const SHROUD_REACH: float = 6.0
const SHROUD_LIFT: float = 2.0
const CUP_EXTRA: float = 1.5
const NEEDLE_LENGTH: float = 6.0
const NEEDLE_SHARE: float = 0.5
const BLOCK_LENGTH: float = 4.0
const BLOCK_EXTRA: float = 4.0
const FORK_REACH: float = 2.5
const FORK_GAP: float = 1.0
const GRIP_WIDTH: float = 5.2
const WRAP_STEP: float = 4.0
const WRAP_SLANT: float = 1.5
const WRAP_WIDTH: float = 2.0
const RIB_STEP: float = 4.0
const RIB_WIDTH: float = 2.0
const RIB_EXTRA: float = 0.7
const SLEEVE_FROM: float = 0.2
const SLEEVE_TO: float = 0.75
const BAND_COUNT: int = 4
const BAND_LENGTH: float = 1.2
const POMMEL_LENGTH: float = 2.5
const POMMEL_EXTRA: float = 1.0
const HOOK_REACH: float = 3.0
const HOOK_WIDTH: float = 2.4
const SPIKE_REACH: float = 6.0
const BALL_EXTRA: float = 1.0
const CAP_LENGTH: float = 3.5
const CAP_EXTRA: float = 3.0
const POMMEL_RING_RADIUS: float = 2.5
const CROSS_REACH: float = 6.0
const CROSS_WIDTH: float = 3.0
const FIN_REACH: float = 6.0
const FIN_BASE: float = 2.5
const BOW_REACH: float = 5.0
const BOW_WIDTH: float = 1.4
const CENTER_REACH: float = 3.0
const CENTER_WIDTH: float = 2.0
const SHINE_WIDTH: float = 1.2
const SHINE_SHARE: float = 0.3
const LIGHT_METAL: float = 0.25
const SHINE_METAL: float = 0.45
const DARK_METAL: float = 0.45


static func draw(canvas: CanvasItem, design: HiltDesign, from: Vector2, to: Vector2, width: float, metal: Color, grip: Color, both_emitters: bool = false) -> void:
	var span: Vector2 = to - from
	if span.length() < 0.01:
		return
	var direction: Vector2 = span.normalized()
	var side: Vector2 = direction.orthogonal()
	canvas.draw_line(from, to, metal, width)
	_draw_grip(canvas, design.grip, from, to, width, direction, side, grip)
	_draw_guard(canvas, design.guard, from, to, width, direction, side, metal)
	canvas.draw_line(from.lerp(to, 0.15) - side * width * SHINE_SHARE, from.lerp(to, 0.85) - side * width * SHINE_SHARE, metal.lightened(SHINE_METAL), SHINE_WIDTH)
	_draw_pommel(canvas, design.pommel, from, width, direction, side, metal)
	_draw_emitter(canvas, design.emitter, to, width, direction, side, metal)
	if both_emitters:
		_draw_emitter(canvas, design.emitter, from, width, -direction, -side, metal)


static func _draw_emitter(canvas: CanvasItem, kind: HiltDesign.Emitter, at: Vector2, width: float, direction: Vector2, side: Vector2, metal: Color) -> void:
	var light: Color = metal.lightened(LIGHT_METAL)
	var half: float = width * 0.5
	match kind:
		HiltDesign.Emitter.RING:
			canvas.draw_line(at - direction * COLLAR_LENGTH, at, light, width + COLLAR_EXTRA)
			canvas.draw_arc(at, RING_RADIUS, 0.0, TAU, 12, metal.lightened(SHINE_METAL), RING_WIDTH)
		HiltDesign.Emitter.FLARE:
			var neck: Vector2 = at - direction * FLARE_LENGTH
			canvas.draw_colored_polygon(PackedVector2Array([neck - side * half, at - side * (half + FLARE_EXTRA), at + side * (half + FLARE_EXTRA), neck + side * half]), light)
		HiltDesign.Emitter.CROWN:
			canvas.draw_line(at - direction * COLLAR_LENGTH, at, light, width + COLLAR_EXTRA)
			for sign_value in [-1.0, 1.0]:
				var root: Vector2 = at + side * sign_value * (half + PRONG_WIDTH * 0.5)
				canvas.draw_line(root, root + direction * CROWN_REACH, metal.lightened(SHINE_METAL), PRONG_WIDTH)
		HiltDesign.Emitter.SHROUD:
			canvas.draw_line(at - direction * COLLAR_LENGTH, at, light, width + COLLAR_EXTRA)
			canvas.draw_colored_polygon(PackedVector2Array([at - side * half, at - side * (half + SHROUD_LIFT) + direction * SHROUD_REACH, at + direction * COLLAR_LENGTH, at + side * half]), metal.darkened(DARK_METAL * 0.5))
		HiltDesign.Emitter.CUP:
			canvas.draw_circle(at - direction * CUP_EXTRA, half + CUP_EXTRA, light)
		HiltDesign.Emitter.NEEDLE:
			canvas.draw_line(at - direction * NEEDLE_LENGTH, at, metal.darkened(DARK_METAL * 0.5), maxf(width * NEEDLE_SHARE, 1.0))
			canvas.draw_line(at - direction, at, metal.lightened(SHINE_METAL), width)
		HiltDesign.Emitter.BLOCK:
			canvas.draw_line(at - direction * BLOCK_LENGTH, at, light, width + BLOCK_EXTRA)
			canvas.draw_line(at - direction, at, metal.lightened(SHINE_METAL), width + BLOCK_EXTRA)
		HiltDesign.Emitter.FORK:
			canvas.draw_line(at - direction * COLLAR_LENGTH, at, light, width + COLLAR_EXTRA)
			for sign_value in [-1.0, 1.0]:
				var root: Vector2 = at + side * sign_value * (half + FORK_GAP)
				canvas.draw_line(root - direction * COLLAR_LENGTH, root + direction * FORK_REACH, metal.lightened(SHINE_METAL), PRONG_WIDTH)


static func _draw_grip(canvas: CanvasItem, kind: HiltDesign.Grip, from: Vector2, to: Vector2, width: float, direction: Vector2, side: Vector2, grip: Color) -> void:
	var length: float = from.distance_to(to)
	match kind:
		HiltDesign.Grip.WRAP:
			canvas.draw_line(from.lerp(to, SLEEVE_FROM), from.lerp(to, SLEEVE_TO), grip, GRIP_WIDTH)
			var at: float = WRAP_STEP
			while at < length - WRAP_STEP:
				var center: Vector2 = from + direction * at
				canvas.draw_line(center - side * width * 0.5, center + direction * WRAP_SLANT + side * width * 0.5, grip.lightened(LIGHT_METAL), WRAP_WIDTH)
				at += WRAP_STEP
		HiltDesign.Grip.RIBS:
			var at: float = RIB_STEP
			while at < length - RIB_STEP * 0.5:
				var center: Vector2 = from + direction * at
				canvas.draw_line(center - side * (width * 0.5 + RIB_EXTRA), center + side * (width * 0.5 + RIB_EXTRA), grip, RIB_WIDTH)
				at += RIB_STEP
		HiltDesign.Grip.SLEEVE:
			canvas.draw_line(from.lerp(to, SLEEVE_FROM), from.lerp(to, SLEEVE_TO), grip, GRIP_WIDTH)
		HiltDesign.Grip.BANDS:
			var count: int = maxi(BAND_COUNT, int(length / (BAND_LENGTH * 6.0)))
			for i in count:
				var center: Vector2 = from.lerp(to, (i + 0.5) / float(count))
				canvas.draw_line(center - direction * BAND_LENGTH, center + direction * BAND_LENGTH, grip, GRIP_WIDTH)


static func _draw_pommel(canvas: CanvasItem, kind: HiltDesign.Pommel, from: Vector2, width: float, direction: Vector2, side: Vector2, metal: Color) -> void:
	var dark: Color = metal.darkened(DARK_METAL)
	match kind:
		HiltDesign.Pommel.FLAT:
			canvas.draw_line(from, from + direction * POMMEL_LENGTH, dark, width + POMMEL_EXTRA)
		HiltDesign.Pommel.HOOK:
			canvas.draw_polyline(PackedVector2Array([from, from - direction * HOOK_REACH + side * HOOK_REACH, from - direction + side * (HOOK_REACH + 2.0)]), metal, HOOK_WIDTH)
		HiltDesign.Pommel.SPIKE:
			canvas.draw_colored_polygon(PackedVector2Array([from - side * width * 0.5, from - direction * SPIKE_REACH, from + side * width * 0.5]), metal.lightened(LIGHT_METAL))
		HiltDesign.Pommel.BALL:
			canvas.draw_circle(from, width * 0.5 + BALL_EXTRA, dark)
		HiltDesign.Pommel.CAP:
			canvas.draw_line(from, from + direction * CAP_LENGTH, dark, width + CAP_EXTRA)
		HiltDesign.Pommel.RING:
			canvas.draw_arc(from - direction * POMMEL_RING_RADIUS, POMMEL_RING_RADIUS, 0.0, TAU, 10, metal.lightened(LIGHT_METAL), RING_WIDTH)


static func _draw_guard(canvas: CanvasItem, kind: HiltDesign.Guard, from: Vector2, to: Vector2, width: float, direction: Vector2, side: Vector2, metal: Color) -> void:
	var at: Vector2 = to - direction * COLLAR_LENGTH
	var half: float = width * 0.5
	match kind:
		HiltDesign.Guard.CROSS:
			canvas.draw_line(at - side * CROSS_REACH, at + side * CROSS_REACH, metal.lightened(0.1), CROSS_WIDTH)
		HiltDesign.Guard.FIN:
			_draw_fin(canvas, at, direction, side, half, metal)
		HiltDesign.Guard.TWIN_FIN:
			_draw_fin(canvas, at, direction, side, half, metal)
			_draw_fin(canvas, at, direction, -side, half, metal)
		HiltDesign.Guard.BOW:
			canvas.draw_polyline(PackedVector2Array([at + side * half, at + side * BOW_REACH - direction, from.lerp(at, 0.3) + side * BOW_REACH, from + side * half]), metal.lightened(0.1), BOW_WIDTH)
		HiltDesign.Guard.CENTER_MARK:
			var middle: Vector2 = from.lerp(to, 0.5)
			canvas.draw_line(middle - side * CENTER_REACH, middle + side * CENTER_REACH, metal.lightened(LIGHT_METAL), CENTER_WIDTH)


static func _draw_fin(canvas: CanvasItem, at: Vector2, direction: Vector2, side: Vector2, half: float, metal: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([at + side * half, at + side * (half + FIN_REACH) - direction * FIN_BASE, at + side * half - direction * FIN_BASE * 1.6]), metal.lightened(0.1))
