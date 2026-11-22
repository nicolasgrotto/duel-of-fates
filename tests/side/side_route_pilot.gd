class_name SideRoutePilot
extends RefCounted

const DEVICE_REACH: float = 34.0

var jumps: int = 0
var attacks: int = 0
var _retreating: bool = false
var _vault_direction: int = 0
var _vault_enemy: int = -1
var _commit_gaps: bool
var _crossing_gap: bool = false


func _init(commit_gaps: bool = false) -> void:
	_commit_gaps = commit_gaps


func plan(sim: SideSimulation, intent: Intent) -> void:
	intent.clear()
	var player: FighterState = sim.player
	var nearest: FighterState = sim.target_of(player)
	if _defend_against_bolt(sim, intent) or _continue_vault(sim, intent):
		return
	intent.move_x = 1
	if _commit_gaps and _cross_gap(sim, intent):
		return
	if nearest != null and absf(nearest.x - player.x) < 137.0 and absf(nearest.y - player.y) < 200.0:
		_fight(sim, intent, nearest, nearest.x - player.x, nearest.y - player.y)
		return
	if _work_objective(sim, intent):
		return
	if nearest != null:
		var dx: float = nearest.x - player.x
		var boundary: float = sim.movement_bounds(player).end.x - sim.config.body_width * 0.5
		if dx >= 0.0:
			_retreating = false
		elif player.x >= sim.level.exit_area.position.x or (sim.gate_closed() and player.x >= boundary - 1.0):
			_retreating = true
		if _retreating:
			intent.move_x = -1
	if player.on_ground and _at_edge_or_wall(sim, intent.move_x):
		intent.press(Intent.Command.JUMP)
		jumps += 1
	elif player.state == FighterState.State.JUMPING and player.vy < 94.0 and player.jumps_used == 1:
		intent.press(Intent.Command.JUMP)
		jumps += 1


func _work_objective(sim: SideSimulation, intent: Intent) -> bool:
	var objective: SideSimulation.SideObjectiveData = sim.current_objective()
	if objective == null or sim.section_done[sim.section] == 1:
		return false
	if objective.kind == SideSimulation.SideObjectiveData.Kind.HOLD:
		return _hold(sim, intent, objective.area)
	var kinds: Array[int] = objective.device_kinds()
	if kinds.is_empty():
		return false
	var player: FighterState = sim.player
	var best: int = -1
	var best_distance: float = INF
	for index in sim.level.devices.size():
		var device: SideSimulation.SideDeviceData = sim.level.devices[index]
		if device.section != sim.section or not kinds.has(device.kind) or sim.device_on[index] == 1:
			continue
		var distance: float = absf(device.rect.get_center().x - player.x)
		if distance < best_distance:
			best = index
			best_distance = distance
	if best < 0:
		return false
	var dx: float = sim.level.devices[best].rect.get_center().x - player.x
	intent.move_x = int(signf(dx)) if dx != 0.0 else player.facing
	if absf(dx) > DEVICE_REACH:
		if player.on_ground and _at_edge_or_wall(sim, intent.move_x):
			intent.press(Intent.Command.JUMP)
			jumps += 1
		return true
	if player.is_free():
		intent.press(Intent.Command.LIGHT)
		attacks += 1
	return true


func _hold(sim: SideSimulation, intent: Intent, area: Rect2) -> bool:
	var player: FighterState = sim.player
	var dx: float = area.get_center().x - player.x
	intent.move_x = int(signf(dx)) if absf(dx) > area.size.x * 0.25 else 0
	if intent.move_x != 0 and player.on_ground and _at_edge_or_wall(sim, intent.move_x):
		intent.press(Intent.Command.JUMP)
		jumps += 1
	return true


func _cross_gap(sim: SideSimulation, intent: Intent) -> bool:
	var player: FighterState = sim.player
	if player.on_ground:
		_crossing_gap = _at_edge_or_wall(sim, 1)
		if _crossing_gap:
			intent.press(Intent.Command.JUMP)
			jumps += 1
	elif _crossing_gap and player.state == FighterState.State.JUMPING and player.vy < 94.0 and player.jumps_used == 1:
		intent.press(Intent.Command.JUMP)
		jumps += 1
	return _crossing_gap


func _defend_against_bolt(sim: SideSimulation, intent: Intent) -> bool:
	var player: FighterState = sim.player
	if not player.on_ground or (not player.is_free() and player.state != FighterState.State.BLOCKING):
		return false
	var closest: float = 6.0
	var threat: Projectile = null
	for bolt in sim.projectiles:
		if not bolt.active or bolt.kind != Projectile.Kind.BOLT or bolt.owner == 0 or bolt.evaded:
			continue
		var distance: float = player.x - bolt.x
		if distance * bolt.vx <= 0.0 or bolt.y < player.y or bolt.y > player.y + sim.config.body_height:
			continue
		var arrival: float = (absf(distance) - sim.config.body_width * 0.5 - bolt.size) / (absf(bolt.vx) * Ticks.DELTA)
		if arrival < closest:
			closest = arrival
			threat = bolt
	if threat == null:
		return false
	intent.move_x = int(signf(threat.x - player.x))
	if player.parry_ticks == FighterState.NO_PARRY and player.parry_lockout_ticks == 0:
		intent.press(Intent.Command.BLOCK)
	elif player.state == FighterState.State.BLOCKING and intent.move_x != player.facing and closest <= 1.0:
		intent.press(Intent.Command.EVADE)
	else:
		intent.hold(Intent.Command.BLOCK)
	return true


func _continue_vault(sim: SideSimulation, intent: Intent) -> bool:
	if _vault_direction == 0:
		return false
	var player: FighterState = sim.player
	var enemy: FighterState = sim.fighters[_vault_enemy]
	var crossed: bool = (player.x - enemy.x) * _vault_direction >= sim.config.body_width + 9.0
	if crossed or not enemy.is_alive():
		_vault_direction = 0
		return false
	intent.move_x = _vault_direction
	if player.on_ground or (player.state == FighterState.State.JUMPING and player.jumps_used == 1 and player.vy < 115.0):
		intent.press(Intent.Command.JUMP)
		jumps += 1
	elif player.state == FighterState.State.JUMPING and player.jumps_used == 2 and not player.air_dash_used:
		intent.press(Intent.Command.DODGE)
	return true


func _fight(sim: SideSimulation, intent: Intent, target: FighterState, dx: float, dy: float) -> void:
	intent.move_x = int(signf(dx))
	var player: FighterState = sim.player
	if dy < -56.0 and player.on_ground and SideBodyResolver.supporting_platform(sim, player, true) >= 0:
		intent.hold(Intent.Command.EVADE)
		intent.press(Intent.Command.JUMP)
		return
	if dy > 50.0 and (player.on_ground or (player.state == FighterState.State.JUMPING and player.jumps_used == 1 and player.vy < 60.0)):
		intent.press(Intent.Command.JUMP)
		jumps += 1
		return
	if absf(dx) > 86.0 or absf(dy) > 56.0:
		return
	if target.state == FighterState.State.BLOCKING and player.on_ground:
		_vault_direction = int(signf(dx))
		_vault_enemy = target.index
		intent.press(Intent.Command.JUMP)
		return
	elif target.is_active() and player.on_ground and not player.is_attacking():
		intent.press(Intent.Command.BLOCK)
	else:
		intent.press(Intent.Command.LIGHT)
	attacks += 1
	intent.move_x = 0


func _at_edge_or_wall(sim: SideSimulation, direction: int) -> bool:
	var p: FighterState = sim.player
	var lead: float = 62.0 if _commit_gaps else 115.0
	var look: float = p.x + lead * direction
	var safe: bool = false
	for platform in sim.solids:
		if look < platform.position.x or look > platform.end.x:
			continue
		if platform.end.y > p.y + 0.1 and platform.position.y < p.y + sim.config.body_height:
			return true
		if platform.end.y <= p.y + 0.1:
			safe = true
	return not safe and p.x > sim.level.world_bounds.position.x + 120.0 and p.x < sim.level.world_bounds.end.x - 120.0
