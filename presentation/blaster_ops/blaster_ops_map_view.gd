class_name BlasterOpsMapView
extends InfiltrationMapView

const PALETTE: UiPalette = preload("res://ui/palette.tres")

var operations: BlasterOpsSimulation
var _revision: int = -1
var _health_hash: int = 0


func attach(sim: BlasterOpsSimulation) -> void:
	operations = sim
	setup(sim.map, sim.config)


func _process(_delta: float) -> void:
	var current: int = 0
	for cover in operations.arena.covers:
		current = current * 31 + int(cover.health)
	current = current * 31 + int(operations.state.secret_claimed)
	if _revision != operations.cover_revision or current != _health_hash:
		_revision = operations.cover_revision
		_health_hash = current
		queue_redraw()


func _draw() -> void:
	super._draw()
	if operations == null:
		return
	_draw_secret()
	for cover in operations.arena.covers:
		if cover.data.cell.x < 0:
			continue
		var position: Vector2 = Vector2(cover.data.cell) * map.tile_size
		if cover.data.trigger:
			_draw_wall(cover.data.cell)
			var slit: Vector2 = Vector2(2.0, 6.0) * config.units_per_pixel
			draw_rect(Rect2(position + (Vector2.ONE * map.tile_size - slit) * 0.5, slit), PALETTE.accent if operations.state.secret_open else PALETTE.tactical_dim)
			continue
		if cover.data.hidden:
			if cover.health > 0.0:
				_draw_wall(cover.data.cell)
			continue
		if cover.data.door:
			if cover.health > 0.0:
				draw_rect(Rect2(position, Vector2.ONE * map.tile_size), PALETTE.infiltration_wall)
				draw_rect(Rect2(position + Vector2.ONE * 4.0, Vector2.ONE * (map.tile_size - 8.0)), PALETTE.danger, false, config.units_per_pixel)
				draw_line(position + Vector2(8.0, map.tile_size * 0.5), position + Vector2(map.tile_size - 8.0, map.tile_size * 0.5), PALETTE.danger, config.units_per_pixel * 2.0)
			continue
		if cover.deployed:
			if cover.health > 0.0:
				var color: Color = PALETTE.accent if cover.data.health <= operations.operations.field_barrier.health else PALETTE.text
				draw_rect(Rect2(position + Vector2.ONE * 4.0, Vector2.ONE * (map.tile_size - 8.0)), PALETTE.background)
				draw_rect(Rect2(position + Vector2.ONE * 4.0, Vector2.ONE * (map.tile_size - 8.0)), color, false, config.units_per_pixel)
				draw_line(position + Vector2(12, 24), position + Vector2(12 + 40 * cover.health / cover.data.health, 24), color, 4.0)
			continue
		var source: Rect2 = Rect2(Vector2(cover.damage_stage() * config.atlas_tile_pixels, 0), Vector2.ONE * config.atlas_tile_pixels)
		draw_texture_rect_region((operations.arena.source as BlasterOpsArenaData).cover_atlas, Rect2(position, Vector2.ONE * map.tile_size), source)


func _draw_wall(cell: Vector2i) -> void:
	var source: Rect2 = Rect2(Vector2(config.atlas_tile_pixels, 0), Vector2.ONE * config.atlas_tile_pixels)
	draw_texture_rect_region(map.tiles, Rect2(Vector2(cell) * map.tile_size, Vector2.ONE * map.tile_size), source)


func _draw_secret() -> void:
	var arena: BlasterOpsArenaData = operations.arena.source as BlasterOpsArenaData
	if arena == null or arena.secret_cache.x < 0:
		return
	if not operations.state.secret_open:
		for y in range(arena.secret_room.position.y, arena.secret_room.end.y):
			for x in range(arena.secret_room.position.x, arena.secret_room.end.x):
				_draw_wall(Vector2i(x, y))
		return
	if operations.state.secret_claimed:
		return
	var center: Vector2 = operations.secret_cache_point
	var size: float = map.tile_size * 0.22
	var outline: PackedVector2Array = [center + Vector2(0, -size - 4.0), center + Vector2(size + 4.0, 0), center + Vector2(0, size + 4.0), center + Vector2(-size - 4.0, 0)]
	var diamond: PackedVector2Array = [center + Vector2(0, -size), center + Vector2(size, 0), center + Vector2(0, size), center + Vector2(-size, 0)]
	draw_colored_polygon(outline, PALETTE.background)
	draw_colored_polygon(diamond, PALETTE.potential)
