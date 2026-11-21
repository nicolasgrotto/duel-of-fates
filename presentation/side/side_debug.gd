class_name SideDebug
extends Node2D

const PALETTE: UiPalette = preload("res://ui/palette.tres")

var sim: SideSimulation


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


func _draw() -> void:
	if sim == null:
		return
	var player: FighterState = sim.player
	draw_arc(Vector2(player.x, -player.y), sim.settings.soft_lock_radius, 0.0, TAU, 48, PALETTE.aurora, 1.5)
	for rect in sim.level.platforms:
		draw_rect(SideTerrain.canvas_rect(rect), PALETTE.accent, false, 1.5)
	for rect in sim.level.one_way_platforms:
		draw_rect(SideTerrain.canvas_rect(rect), PALETTE.aurora, false, 1.5)
	for index in sim.level.devices.size():
		var device: SideSimulation.SideDeviceData = sim.level.devices[index]
		draw_rect(SideTerrain.canvas_rect(device.rect), PALETTE.eclipse if sim.device_on[index] == 0 else PALETTE.aurora, false, 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(device.rect.position.x, -device.rect.end.y - 6.0), "%s s%d %s" % [SideSimulation.SideDeviceData.Kind.keys()[device.kind], device.section, "on" if sim.device_on[index] == 1 else "off"], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, PALETTE.text)
	for index in sim.sections.size():
		var start: float = maxf(sim.sections[index].start_x, sim.level.world_bounds.position.x)
		draw_line(Vector2(start, -sim.level.world_bounds.end.y), Vector2(start, -sim.level.world_bounds.position.y), PALETTE.accent if index == sim.section else PALETTE.secondary, 1.0)
		draw_string(ThemeDB.fallback_font, Vector2(start + 6.0, -sim.level.world_bounds.end.y + 18.0), "section %d%s" % [index + 1, " done" if sim.section_done[index] == 1 else ""], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, PALETTE.text)
	for index in sim.actor_count:
		var actor: FighterState = sim.fighters[index]
		if not actor.is_alive():
			continue
		draw_rect(SideTerrain.canvas_rect(CombatGeometry.hurtbox(sim.config, actor)), PALETTE.aurora, false, 1.5)
		if actor.is_active():
			draw_rect(SideTerrain.canvas_rect(CombatGeometry.hitbox(sim.config, actor, actor.move)), PALETTE.eclipse, false, 1.5)
		var label: String = "%d %s / %s  x%.0f y%.0f  v(%.0f %.0f)  V%.0f F%.0f → %d" % [index, FighterState.State.keys()[actor.state], FighterState.Phase.keys()[actor.move_phase], actor.x, actor.y, actor.vx, actor.vy, actor.vigor, actor.flow, sim.target_indices[index]]
		draw_string(ThemeDB.fallback_font, Vector2(actor.x - 100.0, -actor.y - sim.config.body_height - 12.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, PALETTE.text)
