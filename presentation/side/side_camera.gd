class_name SideCamera
extends Camera2D

var sim: SideSimulation
var follow_target: Vector2
var _last_facing: int = 1
var _ground_height: float = 0.0


func start(simulation: SideSimulation) -> void:
	if sim != simulation:
		_ground_height = maxf(simulation.player.y, 0.0)
	sim = simulation
	_last_facing = sim.player.facing
	_update_target()
	position = follow_target
	force_update_scroll()


func _process(delta: float) -> void:
	if sim == null:
		return
	_update_target()
	position = position.lerp(follow_target, 1.0 - exp(-delta * sim.settings.camera_response))


func _update_target() -> void:
	var player: FighterState = sim.player
	if not is_zero_approx(player.vx):
		_last_facing = int(signf(player.vx))
	var half_width: float = get_viewport_rect().size.x * 0.5 / zoom.x
	var left: float = sim.level.world_bounds.position.x + half_width
	var right: float = sim.level.world_bounds.end.x - half_width
	var center_x: float = sim.level.world_bounds.get_center().x
	if left <= right:
		center_x = clampf(player.x + _last_facing * sim.settings.camera_look_ahead, left, right)
	if player.on_ground:
		_ground_height = player.y
	var airborne: float = maxf(player.y - _ground_height, 0.0)
	var center_y: float = _ground_height + sim.settings.camera_lift + airborne * sim.settings.camera_air_follow
	if sim.boss_engaged:
		center_x = sim.level.boss_section.get_center().x
		center_y = sim.level.boss_section.position.y + sim.settings.camera_lift
	follow_target = Vector2(center_x, -center_y)
