class_name DebugOverlay
extends CanvasLayer

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const MARGIN: float = 24.0
const HEADER_TOP: float = 130.0
const TOP: float = 215.0
const BOX_ALPHA: float = 0.25
const LINE_WIDTH: float = 1.5
const STATS_INTERVAL: float = 0.5

signal glow_toggle_requested

var sim: MatchSimulation
var runner: TickRunner
var views: Array[FighterView] = []
var always_show_boxes: bool = false
var screen_glow: bool = false
var stage: PixelStage

var _stats: FrameStats = FrameStats.new()
var _stats_clock: float = 0.0

var _world_drawer: Node2D
var _labels: Array[Label] = []
var _header: Label


func _ready() -> void:
	layer = 40
	_header = _label(HORIZONTAL_ALIGNMENT_LEFT)
	_header.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_header.offset_left = MARGIN
	_header.offset_top = HEADER_TOP
	for i in 2:
		var label: Label = _label(HORIZONTAL_ALIGNMENT_RIGHT if i == 1 else HORIZONTAL_ALIGNMENT_LEFT)
		label.set_anchors_preset(Control.PRESET_TOP_RIGHT if i == 1 else Control.PRESET_TOP_LEFT)
		label.grow_horizontal = Control.GROW_DIRECTION_BEGIN if i == 1 else Control.GROW_DIRECTION_END
		label.offset_left = -MARGIN if i == 1 else MARGIN
		label.offset_right = -MARGIN if i == 1 else MARGIN
		label.offset_top = TOP
		_labels.append(label)
	_set_visible(false)


func attach(world: Node2D, simulation: MatchSimulation, tick_runner: TickRunner) -> void:
	sim = simulation
	runner = tick_runner
	if _world_drawer == null:
		_world_drawer = Node2D.new()
		_world_drawer.z_index = 50
		_world_drawer.draw.connect(_draw_world)
		world.add_child(_world_drawer)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"debug_overlay"):
		_set_visible(not _header.visible)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"debug_glow") and _header.visible:
		glow_toggle_requested.emit()
		_stats.reset()
		get_viewport().set_input_as_handled()


func _set_visible(value: bool) -> void:
	_header.visible = value
	for label in _labels:
		label.visible = value


func _process(delta: float) -> void:
	_stats.tick()
	if sim == null:
		return
	if _world_drawer != null:
		_world_drawer.visible = _header.visible or always_show_boxes
		_world_drawer.queue_redraw()
	if not _header.visible:
		return
	_stats_clock += delta
	if _stats_clock < STATS_INTERVAL:
		return
	_stats_clock = 0.0
	_stats.refresh()
	_header.text = _frame_lines() + "\n" + "FPS %d  tick %d  round %d  %s %d  lock cd %d  cinematic %d  contacts %d (%d)" % [
		Engine.get_frames_per_second(), sim.tick, sim.round_number,
		MatchSimulation.Phase.keys()[sim.phase].to_lower(), sim.phase_ticks, sim.lock_cooldown_ticks, sim.cinematic_ticks,
		sim.contact_streak, sim.contact_idle_ticks,
	]
	if runner != null and runner.objective != null:
		_header.text += "\n" + "\n".join(runner.objective.debug_lines())
	for i in 2:
		_labels[i].text = "\n".join(_fighter_lines(i))


func _frame_lines() -> String:
	var screen: Vector2i = get_window().size
	var grid: Vector2i = stage.viewport.size if stage != null else Vector2i.ZERO
	var scale: float = stage.pixel_scale if stage != null else 0.0
	var lights: int = 0
	for view in views:
		lights += view.light_count()
	return "%s  %dx%d  grid %dx%d x%.2f  glow %s  lights %d\nwindow %ds: typical %.0f FPS (%.1f ms)  1%% low %.0f  min %.0f  over %.0f ms: %d" % [
		RenderingServer.get_video_adapter_name(), screen.x, screen.y, grid.x, grid.y, scale, "on" if screen_glow else "off", lights,
		int(_stats.seconds), FrameStats.fps(_stats.typical_ms), _stats.typical_ms, FrameStats.fps(_stats.low_ms), FrameStats.fps(_stats.worst_ms), FrameStats.SPIKE_MS, _stats.spikes,
	]


func _fighter_lines(i: int) -> PackedStringArray:
	var fighter: FighterState = sim.fighters[i]
	var lines: PackedStringArray = [
		"%s  %s %d" % [fighter.character.id, FighterState.State.keys()[fighter.state].to_lower(), fighter.state_ticks],
		"pos %.0f, %.0f  vel %.0f, %.0f  facing %d" % [fighter.x, fighter.y, fighter.vx, fighter.vy, fighter.facing],
		"health %.1f / %.0f  vigor %.1f / %.0f" % [fighter.health, fighter.max_health, fighter.vigor, fighter.max_vigor],
		"exhausted %s  wound %s  freeze %d  reserve %.0f" % [fighter.exhausted, FighterState.Wound.keys()[fighter.wound].to_lower(), fighter.freeze_ticks, fighter.guard_reserve],
		"buffer %s %d" % [FighterState.Action.keys()[fighter.buffered_action].to_lower(), fighter.buffer_ticks],
	]
	lines.append("singularity %s  ticks %d  wave %d  mass %d  aim %s" % [FighterState.SingularityPhase.keys()[fighter.singularity_phase], fighter.singularity_ticks, fighter.singularity_wave, fighter.singularity_mass, str(fighter.singularity_aim)])
	lines.append("instinct %d  counter %d  motion %s (%d)" % [fighter.instinct_ticks, fighter.instinct_counter_ticks, FighterState.InstinctMotion.keys()[fighter.instinct_motion], fighter.instinct_evade_ticks])
	lines.append("bolts out %d  burst left %d" % [_bolts_owned(i), fighter.bolts_left])
	if fighter.carried_blaster() != null:
		lines.append("blaster %s  draw %d  out %s  guard return %d" % [fighter.carried_blaster().id, fighter.carried_blaster().draw_ticks(), fighter.sidearm_out, fighter.sidearm_guard_ticks])
	lines.append_array(sim.state_logic(fighter).debug_lines(sim, fighter))
	if i < views.size():
		lines.append_array(views[i].intro_debug_lines())
		if fighter.state == FighterState.State.BLOCKING:
			lines.append_array(views[i].guard_debug_lines())
		lines.append(views[i].finisher_debug_line())
		lines.append(views[i].impact_debug_line())
	if runner != null and i < runner.controllers.size():
		var intent: Intent = runner.intents[i]
		lines.append("intent move %d  held %s  pressed %s" % [intent.move_x, _bits(intent.held), _bits(intent.pressed)])
		lines.append_array(runner.controllers[i].debug_lines())
	return lines


func _bolts_owned(index: int) -> int:
	var count: int = 0
	for projectile in sim.projectiles:
		if projectile.active and projectile.kind == Projectile.Kind.BOLT and projectile.owner == index:
			count += 1
	return count


func _bits(mask: int) -> String:
	var names: PackedStringArray = []
	for command in Intent.Command.values():
		if mask & command:
			names.append(Intent.Command.find_key(command).to_lower())
	return ",".join(names) if not names.is_empty() else "-"


func _draw_world() -> void:
	var config: CombatConfig = sim.config
	for fighter in sim.fighters:
		_box(CombatGeometry.hurtbox(config, fighter), PALETTE.aurora)
		if fighter.is_active() and fighter.move != null:
			_box(CombatGeometry.hitbox(config, fighter, fighter.move), PALETTE.danger)
			if fighter.move.can_clash():
				_box(CombatGeometry.blade_box(config, fighter, fighter.move), PALETTE.accent)
	for projectile in sim.projectiles:
		if projectile.active and projectile.kind == Projectile.Kind.BOLT:
			_box(Rect2(projectile.x - projectile.size, projectile.y - projectile.size, projectile.size * 2.0, projectile.size * 2.0), PALETTE.bolt)


func _box(rect: Rect2, color: Color) -> void:
	var screen_rect: Rect2 = Rect2(rect.position.x, -rect.end.y, rect.size.x, rect.size.y)
	_world_drawer.draw_rect(screen_rect, Color(color, BOX_ALPHA))
	_world_drawer.draw_rect(screen_rect, color, false, LINE_WIDTH)


func _label(alignment: HorizontalAlignment) -> Label:
	var label: Label = Label.new()
	label.theme_type_variation = &"DebugLabel"
	label.horizontal_alignment = alignment
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label
