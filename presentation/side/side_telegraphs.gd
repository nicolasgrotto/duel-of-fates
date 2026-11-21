extends Node2D

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const AIM_LENGTH: float = 1400.0
const AIM_HEIGHT: float = 0.62
const POINT_RADIUS: float = 7.5

var sim: SideSimulation


func _process(_delta: float) -> void:
	if sim != null:
		queue_redraw()


func _draw() -> void:
	if sim == null:
		return
	for index in range(1, sim.actor_count):
		var data: SideEnemyData = sim.occupant(index)
		if data == null or not sim.combatant_active(index):
			continue
		var fighter: FighterState = sim.fighters[index]
		if data.tactic == SideEnemyData.Tactic.SNIPER and sim.aim_ticks[index] > 0:
			var from: Vector2 = Vector2(fighter.x, -(fighter.y + sim.config.body_height * AIM_HEIGHT))
			var color: Color = PALETTE.danger if sim.aim_locked(index) else PALETTE.danger.darkened(0.45)
			draw_line(from, from + Vector2(fighter.facing * AIM_LENGTH, 0.0), color, 1.5)
		elif data.tactic == SideEnemyData.Tactic.ACROBAT:
			for point in data.jump_points:
				draw_arc(Vector2(point.x, -point.y - POINT_RADIUS), POINT_RADIUS, 0.0, TAU, 12, PALETTE.danger.darkened(0.3), 1.5)
