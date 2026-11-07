class_name SceneryLayer
extends Node2D

enum Kind { SKY, DISC, RIDGE, TOWERS, COLUMNS, TRUNKS, CRYSTALS, CEILING, CLOUDS, SHIP, MONASTERY, BRUTALIST, RING, FLOOR, MIRAGE, LAVA }
enum Disc { MOON, SUN, PLANET, ECLIPSE }
enum Floor { STONE, WATER, ROOF, METAL, MOSS, SALT, DECK, SNOW, POLISHED, BASALT }

const SKY_TOP: float = -2400.0
const SKY_BOTTOM: float = 900.0
const FLOOR_DEPTH: float = 900.0
const STAR_COUNT: int = 140
const LAVA_FALL_WIDTH: float = 6.0
const LAVA_FALL_HEIGHT: float = 160.0
const LAVA_CRUST_ALPHA: float = 0.55
const BASALT_CRACKS: int = 18

@export var kind: Kind = Kind.SKY
@export var base_color: Color = Color("#0b0f18")
@export var detail_color: Color = Color("#141a26")
@export var accent_color: Color = Color("#3a5470")
@export var span: float = 3600.0
@export var level: float = 0.0
@export var height: float = 600.0
@export var spacing: float = 300.0
@export var element_width: float = 80.0
@export var bands: int = 7
@export var radius: float = 160.0
@export var disc: Disc = Disc.MOON
@export var floor_style: Floor = Floor.STONE
@export var arena_width: float = 1200.0
@export var stars: bool = false
@export var drift: float = 0.0
@export var lit_by_blades: bool = true
@export var seed_value: int = 3

var _offset: float = 0.0
var _time: float = 0.0
var _batching: bool = false
var _vertices: PackedVector2Array = PackedVector2Array()
var _colors: PackedColorArray = PackedColorArray()
var _meshes: Array[ArrayMesh] = []


func _ready() -> void:
	if not lit_by_blades:
		light_mask = 0
	set_process(drift != 0.0 or kind == Kind.MIRAGE or kind == Kind.LAVA)


func _process(delta: float) -> void:
	_offset = fposmod(_offset + drift * delta, spacing * 4.0)
	_time += delta
	queue_redraw()


func _draw() -> void:
	_vertices = PackedVector2Array()
	_colors = PackedColorArray()
	_meshes.clear()
	_batching = not is_processing()
	_draw_kind()
	_flush()


func _draw_kind() -> void:
	match kind:
		Kind.SKY:
			_draw_sky()
		Kind.DISC:
			_draw_disc()
		Kind.RIDGE:
			_draw_ridge()
		Kind.TOWERS:
			_draw_towers()
		Kind.COLUMNS:
			_draw_columns()
		Kind.TRUNKS:
			_draw_trunks()
		Kind.CRYSTALS:
			_draw_crystals()
		Kind.CEILING:
			_draw_ceiling()
		Kind.CLOUDS:
			_draw_clouds()
		Kind.SHIP:
			_draw_ship()
		Kind.MONASTERY:
			_draw_monastery()
		Kind.BRUTALIST:
			_draw_brutalist()
		Kind.RING:
			_draw_ring()
		Kind.FLOOR:
			_draw_floor()
		Kind.MIRAGE:
			_draw_mirage()
		Kind.LAVA:
			_draw_lava()


func _rect(rect: Rect2, color: Color) -> void:
	if not _batching:
		draw_rect(rect, color)
		return
	var a: Vector2 = rect.position
	var c: Vector2 = rect.end
	var b: Vector2 = Vector2(c.x, a.y)
	var d: Vector2 = Vector2(a.x, c.y)
	_quad(a, b, c, d, color)


func _line(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	if not _batching:
		draw_line(from, to, color, width)
		return
	var side: Vector2 = (to - from).normalized().orthogonal() * width * 0.5
	_quad(from - side, to - side, to + side, from + side, color)


func _polygon(points: PackedVector2Array, color: Color) -> void:
	if not _batching:
		draw_colored_polygon(points, color)
		return
	var triangles: PackedInt32Array = Geometry2D.triangulate_polygon(points)
	for index in triangles:
		_vertices.append(points[index])
		_colors.append(color)


func _circle(center: Vector2, circle_radius: float, color: Color) -> void:
	_flush()
	draw_circle(center, circle_radius, color)


func _arc(center: Vector2, arc_radius: float, from_angle: float, to_angle: float, points: int, color: Color, width: float) -> void:
	_flush()
	draw_arc(center, arc_radius, from_angle, to_angle, points, color, width)


func _quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, color: Color) -> void:
	for point in [a, b, c, a, c, d]:
		_vertices.append(point)
		_colors.append(color)


func _flush() -> void:
	if _vertices.is_empty():
		return
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _vertices
	arrays[Mesh.ARRAY_COLOR] = _colors
	var mesh: ArrayMesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_meshes.append(mesh)
	draw_mesh(mesh, null)
	_vertices = PackedVector2Array()
	_colors = PackedColorArray()


func _rng() -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _snap(value: float) -> float:
	return snappedf(value, PixelGrid.units)


func _draw_sky() -> void:
	var top: float = level - height
	var band: float = _snap(height / maxf(bands, 1))
	_rect(Rect2(-span, SKY_TOP, span * 2.0, top - SKY_TOP), base_color)
	for i in bands:
		var color: Color = base_color.lerp(detail_color, float(i + 1) / bands)
		_rect(Rect2(-span, top + band * i, span * 2.0, band + PixelGrid.units), color)
	_rect(Rect2(-span, top + band * bands, span * 2.0, SKY_BOTTOM - top - band * bands), detail_color)
	if stars:
		var rng: RandomNumberGenerator = _rng()
		for i in STAR_COUNT:
			var at: Vector2 = Vector2(_snap(rng.randf_range(-span, span)), _snap(rng.randf_range(SKY_TOP * 0.5, top + band * 2.0)))
			var bright: float = rng.randf_range(0.3, 1.0)
			_rect(Rect2(at, Vector2.ONE * PixelGrid.units), Color(accent_color, bright))


func _draw_disc() -> void:
	var center: Vector2 = Vector2(0.0, level)
	match disc:
		Disc.MOON:
			_circle(center, radius * 1.35, Color(base_color, 0.08))
			_circle(center, radius, base_color)
			var rng: RandomNumberGenerator = _rng()
			for i in 6:
				var spot: Vector2 = center + Vector2(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.6, 0.6)) * radius
				_circle(spot, radius * rng.randf_range(0.08, 0.2), detail_color)
		Disc.SUN:
			for i in 3:
				_circle(center, radius * (1.0 + 0.25 * (3 - i)), Color(base_color, 0.08 * (i + 1)))
			_circle(center, radius, base_color)
			_rect(Rect2(center.x - radius * 2.0, center.y + radius * 0.35, radius * 4.0, radius * 2.0), detail_color)
		Disc.PLANET:
			_circle(center, radius + PixelGrid.units * 6.0, Color(accent_color, 0.35))
			_circle(center, radius + PixelGrid.units * 2.0, accent_color)
			_circle(center, radius, base_color)
			_circle(center + Vector2(radius * 0.35, 0.0), radius * 0.92, detail_color)
		Disc.ECLIPSE:
			for i in 4:
				_circle(center, radius * (1.0 + 0.12 * (4 - i)), Color(accent_color, 0.08 * (i + 1)))
			_arc(center, radius + PixelGrid.units * 2.0, 0.0, TAU, 64, accent_color, PixelGrid.units * 2.0)
			_circle(center, radius, base_color)
			_arc(center, radius * 1.6, -0.4, 0.4 + PI, 64, Color(accent_color, 0.5), PixelGrid.units)


func _draw_ridge() -> void:
	var rng: RandomNumberGenerator = _rng()
	var points: PackedVector2Array = [Vector2(-span, SKY_BOTTOM)]
	var x: float = -span
	while x <= span:
		points.append(Vector2(_snap(x), _snap(level - height * rng.randf_range(0.35, 1.0))))
		x += spacing * rng.randf_range(0.5, 1.2)
	points.append(Vector2(span, SKY_BOTTOM))
	_polygon(points, base_color)
	for i in range(1, points.size() - 1):
		var peak: Vector2 = points[i]
		if peak.y < level - height * 0.7:
			var cap: PackedVector2Array = [peak, peak + Vector2(spacing * 0.18, height * 0.16), peak + Vector2(-spacing * 0.18, height * 0.16)]
			_polygon(cap, detail_color)


func _draw_towers() -> void:
	var rng: RandomNumberGenerator = _rng()
	var x: float = -span
	while x < span:
		var width: float = _snap(element_width * rng.randf_range(0.6, 1.6))
		var top: float = _snap(level - height * rng.randf_range(0.4, 1.0))
		_rect(Rect2(x, top, width, SKY_BOTTOM - top), base_color)
		var row: float = top + PixelGrid.units * 8.0
		while row < level + 200.0:
			var column: float = x + PixelGrid.units * 4.0
			while column < x + width - PixelGrid.units * 4.0:
				if rng.randf() < 0.12:
					_rect(Rect2(column, row, PixelGrid.units * 2.0, PixelGrid.units * 3.0), detail_color)
				column += PixelGrid.units * 6.0
			row += PixelGrid.units * 10.0
		if rng.randf() < 0.45:
			_draw_glyph_sign(Vector2(x + width * 0.5, top + rng.randf_range(40.0, 160.0)), rng)
		x += width + _snap(spacing * rng.randf_range(0.1, 0.5))


func _draw_glyph_sign(at: Vector2, rng: RandomNumberGenerator) -> void:
	var glyphs: int = rng.randi_range(2, 4)
	var start: Vector2 = Vector2(_snap(at.x - glyphs * PixelGrid.units * 5.0), _snap(at.y))
	_rect(Rect2(start - Vector2(PixelGrid.units * 2.0, PixelGrid.units * 2.0), Vector2(glyphs * PixelGrid.units * 10.0 + PixelGrid.units * 2.0, PixelGrid.units * 12.0)), Color(accent_color, 0.12))
	for i in glyphs:
		var origin: Vector2 = start + Vector2(i * PixelGrid.units * 10.0, 0.0)
		for stroke in 3:
			var vertical: bool = rng.randf() < 0.5
			var offset: Vector2 = Vector2(_snap(rng.randf_range(0.0, 6.0)), _snap(rng.randf_range(0.0, 6.0)))
			var size: Vector2 = Vector2(PixelGrid.units, PixelGrid.units * 4.0) if vertical else Vector2(PixelGrid.units * 4.0, PixelGrid.units)
			_rect(Rect2(origin + offset, size), accent_color)


func _draw_columns() -> void:
	var rng: RandomNumberGenerator = _rng()
	var x: float = -span
	var index: int = 0
	while x < span:
		var width: float = _snap(element_width * rng.randf_range(0.8, 1.2))
		var top: float = _snap(level - height * rng.randf_range(0.3, 1.0))
		_rect(Rect2(x, top, width, level - top), base_color)
		_rect(Rect2(x + PixelGrid.units * 2.0, top, PixelGrid.units * 2.0, level - top), detail_color)
		_rect(Rect2(x - PixelGrid.units * 4.0, level - PixelGrid.units * 8.0, width + PixelGrid.units * 8.0, PixelGrid.units * 8.0), base_color)
		for step in 3:
			var chunk: float = _snap(width / 3.0)
			_rect(Rect2(x + chunk * step, top - PixelGrid.units * rng.randi_range(0, 4), chunk, PixelGrid.units * 4.0), base_color)
		if index % 3 == 1:
			_arc(Vector2(x + width + spacing * 0.5, top + height * 0.25), spacing * 0.5, PI, PI * 1.55, 18, base_color, element_width * 0.5)
		index += 1
		x += width + _snap(spacing * rng.randf_range(0.7, 1.3))


func _draw_trunks() -> void:
	var rng: RandomNumberGenerator = _rng()
	_rect(Rect2(-span, level - height - 400.0, span * 2.0, 460.0), base_color)
	var x: float = -span
	while x < span:
		var width: float = _snap(element_width * rng.randf_range(0.6, 1.4))
		_rect(Rect2(x, level - height - 100.0, width, height + 100.0), base_color)
		_rect(Rect2(x + width * 0.25, level - height - 100.0, PixelGrid.units * 2.0, height + 100.0), detail_color)
		var root: PackedVector2Array = [Vector2(x - width * 0.6, level), Vector2(x, level - height * 0.12), Vector2(x + width, level - height * 0.12), Vector2(x + width * 1.6, level)]
		_polygon(root, base_color)
		for spot in rng.randi_range(2, 5):
			var at: Vector2 = Vector2(_snap(x + rng.randf_range(0.0, width)), _snap(level - rng.randf_range(20.0, height * 0.8)))
			_rect(Rect2(at, Vector2(PixelGrid.units * 4.0, PixelGrid.units * 2.0)), accent_color)
			_rect(Rect2(at + Vector2(PixelGrid.units, -PixelGrid.units), Vector2(PixelGrid.units * 2.0, PixelGrid.units)), accent_color.lightened(0.2))
		x += width + _snap(spacing * rng.randf_range(0.6, 1.4))


func _draw_crystals() -> void:
	var rng: RandomNumberGenerator = _rng()
	var x: float = -span
	while x < span:
		for shard in rng.randi_range(2, 4):
			var w: float = element_width * rng.randf_range(0.3, 0.7)
			var h: float = height * rng.randf_range(0.4, 1.0)
			var lean: float = rng.randf_range(-0.4, 0.4) * h
			var base_x: float = x + shard * w * 0.7
			var points: PackedVector2Array = [Vector2(base_x, level), Vector2(base_x + w, level), Vector2(base_x + w * 0.6 + lean, level - h), Vector2(base_x + w * 0.3 + lean, level - h * 0.92)]
			_polygon(points, base_color)
			_line(points[2], points[1], accent_color, PixelGrid.units)
			_line(points[2], points[0].lerp(points[1], 0.45), detail_color, PixelGrid.units)
		x += _snap(spacing * rng.randf_range(0.7, 1.5))


func _draw_ceiling() -> void:
	var rng: RandomNumberGenerator = _rng()
	_rect(Rect2(-span, SKY_TOP, span * 2.0, level - SKY_TOP), base_color)
	var x: float = -span
	while x < span:
		var w: float = element_width * rng.randf_range(0.4, 1.2)
		var h: float = height * rng.randf_range(0.2, 1.0)
		_polygon(PackedVector2Array([Vector2(x, level - PixelGrid.units), Vector2(x + w, level - PixelGrid.units), Vector2(x + w * 0.5, level + h)]), base_color)
		_line(Vector2(x + w * 0.5, level + h), Vector2(x + w * 0.8, level), detail_color, PixelGrid.units)
		x += _snap(spacing * rng.randf_range(0.3, 0.9))


func _draw_clouds() -> void:
	var rng: RandomNumberGenerator = _rng()
	var x: float = -span - spacing * 4.0 + _offset
	while x < span + spacing * 4.0:
		var w: float = _snap(element_width * rng.randf_range(1.0, 3.0))
		var h: float = _snap(height * rng.randf_range(0.4, 1.0))
		_rect(Rect2(x, level - h, w, h + 400.0), base_color)
		_rect(Rect2(x + w * 0.15, level - h - PixelGrid.units * 6.0, w * 0.6, PixelGrid.units * 6.0), base_color)
		_rect(Rect2(x + w * 0.15, level - h - PixelGrid.units * 6.0, w * 0.6, PixelGrid.units), detail_color)
		x += w + _snap(spacing * rng.randf_range(0.0, 0.6))


func _draw_ship() -> void:
	var half: float = arena_width * 0.5
	var bridge: Rect2 = Rect2(-half - 360.0, level - height, 300.0, height)
	_rect(bridge, base_color)
	_rect(Rect2(bridge.position + Vector2(20.0, 30.0), Vector2(260.0, PixelGrid.units * 6.0)), detail_color)
	for i in 6:
		_rect(Rect2(bridge.position + Vector2(30.0 + i * 42.0, 34.0), Vector2(PixelGrid.units * 8.0, PixelGrid.units * 3.0)), Color(accent_color, 0.4))
	_rect(Rect2(half + 140.0, level - height * 1.6, PixelGrid.units * 6.0, height * 1.6), base_color)
	for i in 3:
		_rect(Rect2(half + 110.0, level - height * (1.4 - i * 0.3), 80.0 - i * 16.0, PixelGrid.units * 2.0), base_color)
	_rect(Rect2(half + 144.0, level - height * 1.6 - PixelGrid.units * 2.0, PixelGrid.units * 2.0, PixelGrid.units * 2.0), accent_color)
	_rect(Rect2(-half - 340.0, level - height - PixelGrid.units * 2.0, PixelGrid.units * 2.0, PixelGrid.units * 2.0), Color("#c8483c"))
	_rect(Rect2(-span, level - PixelGrid.units * 14.0, span * 2.0, PixelGrid.units * 2.0), base_color)
	var post: float = -span
	while post < span:
		_rect(Rect2(post, level - PixelGrid.units * 14.0, PixelGrid.units * 2.0, PixelGrid.units * 14.0), base_color)
		post += 80.0


func _draw_monastery() -> void:
	var rng: RandomNumberGenerator = _rng()
	var half: float = arena_width * 0.5
	for side in [-1.0, 1.0]:
		for terrace in 3:
			var width: float = 260.0 - terrace * 40.0
			var x: float = half * side + (60.0 + terrace * 50.0) * side - (width if side < 0.0 else 0.0)
			var top: float = level - 90.0 - terrace * 110.0
			_rect(Rect2(x, top, width, 110.0 + terrace * 110.0), base_color)
			var roof: PackedVector2Array = [Vector2(x - 24.0, top), Vector2(x + width + 24.0, top), Vector2(x + width * 0.5, top - 44.0)]
			_polygon(roof, detail_color)
			for window in 3:
				if rng.randf() < 0.5:
					_rect(Rect2(x + 30.0 + window * 60.0, top + 36.0, PixelGrid.units * 4.0, PixelGrid.units * 6.0), Color(accent_color, 0.35))
		var tower_x: float = half * side + 420.0 * side - (60.0 if side < 0.0 else 0.0)
		_rect(Rect2(tower_x, level - 520.0, 60.0, 520.0), base_color)
		_polygon(PackedVector2Array([Vector2(tower_x - 16.0, level - 520.0), Vector2(tower_x + 76.0, level - 520.0), Vector2(tower_x + 30.0, level - 600.0)]), detail_color)


func _draw_brutalist() -> void:
	var window: Rect2 = Rect2(-radius * 1.6, level - height, radius * 3.2, height * 0.8)
	var wall_top: float = level - height * 1.6
	_rect(Rect2(-span, SKY_TOP, span * 2.0, window.position.y - SKY_TOP), base_color)
	_rect(Rect2(-span, window.end.y, span * 2.0, level - window.end.y + 40.0), base_color)
	_rect(Rect2(-span, window.position.y, span - window.size.x * 0.5, window.size.y), base_color)
	_rect(Rect2(window.end.x, window.position.y, span - window.end.x, window.size.y), base_color)
	var x: float = -span
	while x < span:
		if x + element_width < window.position.x - PixelGrid.units * 8.0 or x > window.end.x + PixelGrid.units * 8.0:
			_rect(Rect2(x, wall_top, element_width, level - wall_top + 40.0), detail_color)
			_rect(Rect2(x + element_width - PixelGrid.units * 2.0, wall_top, PixelGrid.units * 2.0, level - wall_top + 40.0), base_color.darkened(0.3))
		x += element_width + spacing
	var block_y: float = wall_top
	while block_y < level:
		if block_y < window.position.y or block_y > window.end.y:
			_rect(Rect2(-span, block_y, span * 2.0, PixelGrid.units), base_color.darkened(0.25))
		block_y += 120.0
	var mullion: float = window.position.x
	while mullion <= window.end.x + 0.5:
		_rect(Rect2(mullion - PixelGrid.units, window.position.y, PixelGrid.units * 3.0, window.size.y), detail_color)
		mullion += window.size.x / 6.0
	var transom: float = window.position.y
	while transom <= window.end.y + 0.5:
		_rect(Rect2(window.position.x, transom - PixelGrid.units, window.size.x, PixelGrid.units * 3.0), detail_color)
		transom += window.size.y / 4.0


func _draw_ring() -> void:
	var center: Vector2 = Vector2(0.0, level + radius)
	for i in 3:
		_arc(center, radius - i * PixelGrid.units * 6.0, PI * 1.08, PI * 1.92, 96, base_color if i == 1 else detail_color, PixelGrid.units * 4.0)
	_arc(center, radius + PixelGrid.units * 6.0, PI * 1.08, PI * 1.92, 96, Color(accent_color, 0.5), PixelGrid.units)


func _draw_mirage() -> void:
	var rng: RandomNumberGenerator = _rng()
	for i in bands:
		var y: float = _snap(level - height * float(i) / bands)
		var x: float = rng.randf_range(-span, span)
		var width: float = _snap(element_width * rng.randf_range(0.5, 1.5))
		var shimmer: float = sin(_time * 7.0 + i * 1.9)
		if shimmer < 0.2:
			continue
		var wobble: float = _snap(sin(_time * 3.0 + i) * PixelGrid.units * 2.0)
		_rect(Rect2(x + wobble, y, width, PixelGrid.units), Color(accent_color, accent_color.a * shimmer))


func _draw_lava() -> void:
	var top: float = _snap(level - height)
	_rect(Rect2(-span, top, span * 2.0, SKY_BOTTOM - top), base_color)
	var rng: RandomNumberGenerator = _rng()
	var row_height: float = height / maxf(bands, 1)
	for band in bands:
		var y: float = _snap(top + PixelGrid.units * 2.0 + band * row_height)
		var speed: float = 1.0 + band * 0.35
		var x: float = -span - spacing + fposmod(_offset * speed + band * 53.0, spacing)
		while x < span:
			var length: float = _snap(element_width * rng.randf_range(0.5, 1.2))
			var wobble: float = _snap(sin(x * 0.013 + _time * 0.8 + band) * PixelGrid.units * 2.0)
			var current: Color = detail_color if band % 2 == 0 else base_color.lerp(detail_color, 0.45)
			_rect(Rect2(_snap(x), y + wobble, length, PixelGrid.units), current)
			if band % 3 == 0:
				_rect(Rect2(_snap(x + length * 0.3), y + wobble, _snap(length * 0.25), PixelGrid.units), Color(accent_color, 0.6))
			var crust: float = _snap(element_width * rng.randf_range(0.3, 0.7))
			_rect(Rect2(_snap(x + length + spacing * 0.2), y, crust, PixelGrid.units * 2.0), Color(base_color.darkened(0.5), LAVA_CRUST_ALPHA))
			x += spacing * rng.randf_range(0.6, 1.0)
	_rect(Rect2(-span, top - PixelGrid.units, span * 2.0, PixelGrid.units), Color(accent_color, 0.7))
	var fall_x: float = -span + radius * 0.5
	var flicker: float = floorf(fmod(_time * 6.0, 1.0) * 3.0) / 3.0
	while fall_x < span:
		var drop: float = LAVA_FALL_HEIGHT * rng.randf_range(0.6, 1.0)
		_rect(Rect2(_snap(fall_x), _snap(top - drop), LAVA_FALL_WIDTH, _snap(drop)), Color(detail_color, 0.75))
		_rect(Rect2(_snap(fall_x + PixelGrid.units), _snap(top - drop), PixelGrid.units, _snap(drop)), Color(accent_color, 0.5 + 0.3 * flicker))
		fall_x += radius * rng.randf_range(0.8, 1.6)


func _draw_floor() -> void:
	var half: float = arena_width * 0.5
	var edge: float = span
	_rect(Rect2(-edge, 0.0, edge * 2.0, FLOOR_DEPTH), base_color)
	match floor_style:
		Floor.STONE, Floor.POLISHED:
			var slab: float = 120.0 if floor_style == Floor.POLISHED else 80.0
			var x: float = -edge
			while x < edge:
				_rect(Rect2(x, 0.0, PixelGrid.units, 40.0), detail_color)
				x += slab
			_rect(Rect2(-edge, 40.0, edge * 2.0, PixelGrid.units), detail_color)
			if floor_style == Floor.POLISHED:
				_rect(Rect2(-edge, PixelGrid.units * 2.0, edge * 2.0, PixelGrid.units), Color(accent_color, 0.25))
		Floor.WATER:
			for i in 6:
				var y: float = PixelGrid.units * 3.0 + i * 14.0
				var x: float = -edge + i * 37.0
				while x < edge:
					_rect(Rect2(x, y, 40.0 + i * 6.0, PixelGrid.units), Color(detail_color, 0.6 - i * 0.08))
					x += 140.0 + i * 20.0
		Floor.ROOF, Floor.METAL, Floor.DECK:
			var plate: float = 60.0 if floor_style != Floor.ROOF else 100.0
			var x: float = -edge
			var index: int = 0
			while x < edge:
				_rect(Rect2(x, 0.0, plate, 30.0), base_color if index % 2 == 0 else base_color.lightened(0.04))
				_rect(Rect2(x, 0.0, PixelGrid.units, 30.0), detail_color)
				if floor_style == Floor.DECK:
					_rect(Rect2(x + 8.0, 10.0, PixelGrid.units * 2.0, PixelGrid.units * 2.0), detail_color.lightened(0.1))
				x += plate
				index += 1
			if floor_style == Floor.ROOF:
				var puddle: float = -edge + 50.0
				while puddle < edge:
					_rect(Rect2(puddle, PixelGrid.units * 2.0, 70.0, PixelGrid.units), Color(accent_color, 0.25))
					puddle += 230.0
		Floor.BASALT:
			var slab: float = 96.0
			var x: float = -edge
			while x < edge:
				_rect(Rect2(x, 0.0, PixelGrid.units, 36.0), detail_color)
				x += slab
			_rect(Rect2(-edge, 36.0, edge * 2.0, PixelGrid.units), detail_color)
			var rng: RandomNumberGenerator = _rng()
			for i in BASALT_CRACKS:
				var crack: Vector2 = Vector2(_snap(rng.randf_range(-half, half)), _snap(rng.randf_range(PixelGrid.units * 2.0, 30.0)))
				for step in 4:
					var next: Vector2 = crack + Vector2(_snap(rng.randf_range(6.0, 16.0)), _snap(rng.randf_range(-4.0, 4.0)))
					_line(crack, next, Color(accent_color, 0.45), PixelGrid.units)
					crack = next
		Floor.MOSS:
			var rng: RandomNumberGenerator = _rng()
			var x: float = -edge
			while x < edge:
				_rect(Rect2(x, -PixelGrid.units * rng.randi_range(0, 2), PixelGrid.units * 2.0, PixelGrid.units * 3.0), detail_color)
				x += PixelGrid.units * rng.randi_range(3, 9)
		Floor.SALT:
			var rng: RandomNumberGenerator = _rng()
			var x: float = -edge
			while x < edge:
				var w: float = rng.randf_range(60.0, 140.0)
				_line(Vector2(x, PixelGrid.units * 2.0), Vector2(x + w * 0.5, rng.randf_range(10.0, 34.0)), detail_color, PixelGrid.units)
				_line(Vector2(x + w * 0.5, rng.randf_range(10.0, 34.0)), Vector2(x + w, PixelGrid.units * 2.0), detail_color, PixelGrid.units)
				x += w
		Floor.SNOW:
			var rng: RandomNumberGenerator = _rng()
			for side in [-1.0, 1.0]:
				var mound: PackedVector2Array = [Vector2(half * side, 0.0), Vector2((half + 160.0) * side, -46.0), Vector2((half + 420.0) * side, -20.0), Vector2(edge * side, 0.0)]
				_polygon(mound, detail_color)
			var x: float = -edge
			while x < edge:
				_rect(Rect2(x, PixelGrid.units, PixelGrid.units * rng.randi_range(2, 6), PixelGrid.units), detail_color)
				x += PixelGrid.units * rng.randi_range(8, 20)
	_rect(Rect2(-edge, 0.0, edge * 2.0, PixelGrid.units), accent_color)
	for side in [-1.0, 1.0]:
		var post_x: float = half * side - (PixelGrid.units * 6.0 if side < 0.0 else 0.0)
		_rect(Rect2(post_x, -height, PixelGrid.units * 6.0, height), detail_color)
		_rect(Rect2(post_x + PixelGrid.units * 2.0, -height, PixelGrid.units * 2.0, height), Color(accent_color, 0.6))
