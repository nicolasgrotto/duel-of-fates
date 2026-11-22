class_name SideCamera
extends Camera2D

var sim: SideSimulation
var follow_target: Vector2
var config: EffectsConfig
var base_zoom: float = 1.0
var _last_facing: int = 1
var _ground_height: float = 0.0
var _shake: float = 0.0
var _shake_left: float = 0.0
var _shake_duration: float = 0.0
var _punch: float = 0.0
var _punch_left: float = 0.0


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
	_apply_impulse(delta)


func impulse(shake: float, duration: float, punch_in: float, _focus: Vector2) -> void:
	if shake > _shake * (_shake_left / maxf(_shake_duration, 0.001)):
		_shake = shake
		_shake_duration = duration
		_shake_left = duration
	if punch_in > 0.0 and config != null:
		_punch = maxf(_punch, punch_in)
		_punch_left = config.punch_in_return


func _apply_impulse(delta: float) -> void:
	offset = Vector2.ZERO
	if _shake_left > 0.0:
		var strength: float = _shake * (_shake_left / maxf(_shake_duration, 0.001))
		offset = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		_shake_left = maxf(_shake_left - delta, 0.0)
	var punch: float = 0.0
	if _punch_left > 0.0 and config != null:
		punch = _punch * (_punch_left / maxf(config.punch_in_return, 0.001))
		_punch_left = maxf(_punch_left - delta, 0.0)
	else:
		_punch = 0.0
	zoom = Vector2.ONE * base_zoom * (1.0 + punch)


static func boss_focus(side: SideSimulation) -> Vector2:
	var arena: Rect2 = side.boss_area()
	return Vector2(arena.get_center().x, maxf(arena.position.y, 0.0) + side.settings.camera_lift)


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
		var focus: Vector2 = boss_focus(sim)
		center_x = focus.x
		center_y = focus.y
	follow_target = Vector2(center_x, -center_y)
