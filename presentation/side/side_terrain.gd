class_name SideTerrain
extends Node2D

const PALETTE: UiPalette = preload("res://ui/palette.tres")

var level: SideLevelData


func _draw() -> void:
	if level == null:
		return
	for rect in level.platforms:
		var platform: Rect2 = canvas_rect(rect)
		draw_rect(platform, PALETTE.tactical_raised)
		draw_rect(Rect2(platform.position, Vector2(platform.size.x, 4.5)), PALETTE.tactical_line_strong)
		draw_line(platform.position, platform.position + Vector2(platform.size.x, 0.0), PALETTE.accent, 1.5)
	for rect in level.one_way_platforms:
		var platform: Rect2 = canvas_rect(rect)
		draw_rect(platform, PALETTE.tactical_line)
		draw_dashed_line(platform.position, platform.position + Vector2(platform.size.x, 0.0), PALETTE.accent, 3.0, 10.5, true)
	for point in level.checkpoints:
		var center: Vector2 = Vector2(point.x, -point.y - 13.5)
		draw_circle(center, 6.0, PALETTE.aurora, false, 1.5)
	var exit_point: Vector2 = Vector2(level.exit_area.get_center().x, -level.exit_area.position.y - 72.0)
	draw_polyline(PackedVector2Array([exit_point + Vector2(-12.0, -12.0), exit_point + Vector2(0.0, -12.0), exit_point + Vector2(12.0, 0.0), exit_point + Vector2(0.0, 12.0), exit_point + Vector2(-12.0, 12.0)]), PALETTE.accent, 3.0)


static func canvas_rect(rect: Rect2) -> Rect2:
	return Rect2(rect.position.x, -rect.end.y, rect.size.x, rect.size.y)
