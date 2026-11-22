class_name SideTerrain
extends Node2D

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const SURFACES: Texture2D = preload("res://assets/side/platform_surfaces.png")
const TILE: Vector2 = Vector2(48.0, 18.0)
const GRID_UNIT: float = 1.5

var level: SideLevelData
var sim: SideSimulation
var _collected: bool = false
var _gate_closed: bool = false
var _boss_engaged: bool = false
var _devices_on: int = -1
var _section: int = -1


func refresh() -> void:
	if sim == null:
		return
	var closed: bool = sim.gate_closed()
	var devices_on: int = sim.capsules_taken() * 100
	for state in sim.device_on:
		devices_on += state
	if _collected != sim.collected or _gate_closed != closed or _boss_engaged != sim.boss_engaged or _devices_on != devices_on or _section != sim.section:
		_collected = sim.collected
		_gate_closed = closed
		_boss_engaged = sim.boss_engaged
		_devices_on = devices_on
		_section = sim.section
		queue_redraw()


func _draw() -> void:
	if level == null:
		return
	for rect in level.platforms:
		var platform: Rect2 = canvas_rect(rect)
		draw_rect(platform, PALETTE.tactical_raised)
		_surface(platform)
		draw_rect(Rect2(platform.position, Vector2(platform.size.x, 4.5)), PALETTE.tactical_line_strong)
		draw_line(platform.position, platform.position + Vector2(platform.size.x, 0.0), PALETTE.accent, 1.5)
	for rect in level.one_way_platforms:
		var platform: Rect2 = canvas_rect(rect)
		draw_rect(platform, PALETTE.tactical_line)
		_surface(platform)
		draw_dashed_line(platform.position, platform.position + Vector2(platform.size.x, 0.0), PALETTE.accent, 3.0, 10.5, true)
	for point in level.checkpoints:
		var center: Vector2 = Vector2(point.x, -point.y - 13.5)
		draw_circle(center, 6.0, PALETTE.aurora, false, 1.5)
	var exit_point: Vector2 = Vector2(level.exit_area.get_center().x, -level.exit_area.position.y - 72.0)
	draw_polyline(PackedVector2Array([exit_point + Vector2(-12.0, -12.0), exit_point + Vector2(0.0, -12.0), exit_point + Vector2(12.0, 0.0), exit_point + Vector2(0.0, 12.0), exit_point + Vector2(-12.0, 12.0)]), PALETTE.accent, 3.0)

	if level.loot_color.a > 0.0 and not _collected and (sim == null or not sim.has_section_loot()):
		_draw_loot()
	if sim != null:
		_draw_devices()
		_draw_capsules()
	if _gate_closed:
		var area: Rect2 = sim.boss_area() if sim != null else level.boss_section
		if area.has_area():
			_draw_gate(area.position.x)
			if _boss_engaged:
				_draw_gate(area.end.x)
		elif sim != null and sim.section + 1 < sim.sections.size():
			_draw_gate(sim.sections[sim.section + 1].start_x)


func _draw_capsules() -> void:
	for index in sim.sections.size():
		var data: SideSimulation.SideSectionData = sim.sections[index]
		if not data.has_loot or sim.capsules[index] == 1:
			continue
		var at: Vector2 = Vector2(data.loot_position.x, -data.loot_position.y - 12.0)
		var edges: PackedVector2Array = [at + Vector2(0.0, -6.0), at + Vector2(6.0, 0.0), at + Vector2(0.0, 6.0), at + Vector2(-6.0, 0.0), at + Vector2(0.0, -6.0)]
		draw_polyline(edges, level.loot_color.darkened(0.28), 1.5)


func _draw_devices() -> void:
	for index in level.devices.size():
		var device: SideSimulation.SideDeviceData = level.devices[index]
		var on: bool = sim.device_on[index] == 1
		var shape: Rect2 = canvas_rect(device.rect)
		match device.kind:
			SideSimulation.SideDeviceData.Kind.DOOR:
				if not on:
					draw_rect(shape, PALETTE.tactical_raised)
					draw_dashed_line(shape.position, shape.position + Vector2(0.0, shape.size.y), PALETTE.danger, 1.5, 13.5)
			SideSimulation.SideDeviceData.Kind.BRIDGE:
				if on:
					draw_rect(shape, PALETTE.tactical_raised)
					draw_line(shape.position, shape.position + Vector2(shape.size.x, 0.0), PALETTE.accent, 1.5)
				else:
					draw_dashed_line(shape.position, shape.position + Vector2(shape.size.x, 0.0), PALETTE.secondary, 1.5, 9.0)
			_:
				draw_rect(shape, PALETTE.tactical_line)
				draw_rect(shape, PALETTE.aurora if on else PALETTE.accent, false, 1.5)


func _surface(platform: Rect2) -> void:
	if level.surface_index < 0:
		return
	var offset: float = 0.0
	var tile_width: float = TILE.x * GRID_UNIT
	while offset < platform.size.x:
		var width: float = minf(tile_width, platform.size.x - offset)
		var height: float = minf(TILE.y * GRID_UNIT, platform.size.y)
		var at: Vector2 = platform.position + Vector2(offset, 0.0)
		var atlas_y: float = level.surface_index * TILE.y
		var src: Rect2 = Rect2(0.0, atlas_y, width / GRID_UNIT, height / GRID_UNIT)
		draw_texture_rect_region(SURFACES, Rect2(at, Vector2(width, height)), src)
		offset += tile_width


func _draw_loot() -> void:
	var at: Vector2 = Vector2(level.loot_position.x, -level.loot_position.y - 12.0)
	var edges: PackedVector2Array = [at + Vector2(0.0, -6.0), at + Vector2(6.0, 0.0), at + Vector2(0.0, 6.0), at + Vector2(-6.0, 0.0), at + Vector2(0.0, -6.0)]
	draw_polyline(edges, level.loot_color.darkened(0.28), 1.5)


func _draw_gate(x: float) -> void:
	var area: Rect2 = sim.boss_area() if sim != null else level.boss_section
	var y: float = -maxf(area.position.y, 0.0) if area.has_area() else 0.0
	draw_rect(Rect2(x - 4.5, y - 187.5, 9.0, 187.5), PALETTE.tactical_raised)
	draw_dashed_line(Vector2(x, y), Vector2(x, y - 187.5), PALETTE.danger, 1.5, 13.5)


static func canvas_rect(rect: Rect2) -> Rect2:
	return Rect2(rect.position.x, -rect.end.y, rect.size.x, rect.size.y)
