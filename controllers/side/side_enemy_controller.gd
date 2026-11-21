class_name SideEnemyController
extends FighterController

const POINT_REACHED: float = 24.0

var data: SideEnemyData
var _next_attack: int = 0
var _next_jump: int = 0
var _patrol_direction: int = -1


func _init(enemy_data: SideEnemyData) -> void:
	data = enemy_data


func produce(sim: MatchSimulation, fighter_index: int, intent: Intent) -> void:
	intent.clear()
	var profile: SideEnemyData = _profile(sim, fighter_index)
	var me: FighterState = sim.fighters[fighter_index]
	var rival: FighterState = sim.opponent_of(me)
	if not me.is_alive():
		return
	if not rival.is_alive() or not _sees(profile, me, rival):
		_patrol(profile, me, intent)
		return
	var offset: float = rival.x - me.x
	match profile.tactic:
		SideEnemyData.Tactic.SNIPER:
			_snipe(sim, fighter_index, profile, me, intent, offset)
		SideEnemyData.Tactic.GRENADIER:
			_lob(sim, profile, me, intent, offset)
		SideEnemyData.Tactic.ACROBAT:
			_leap(sim, profile, me, rival, intent, offset)
		SideEnemyData.Tactic.ADEPT:
			_channel(sim, profile, me, intent, offset)
		_:
			_classic(sim, profile, me, intent, offset)


func _profile(sim: MatchSimulation, fighter_index: int) -> SideEnemyData:
	var side: SideSimulation = sim as SideSimulation
	if side != null:
		var current: SideEnemyData = side.occupant(fighter_index)
		if current != null:
			return current
	return data


func _sees(profile: SideEnemyData, me: FighterState, rival: FighterState) -> bool:
	return absf(rival.x - me.x) <= profile.sight_range and absf(me.y - rival.y) <= profile.vertical_range


func _patrol(profile: SideEnemyData, me: FighterState, intent: Intent) -> void:
	if profile.patrol_range <= 0.0 or profile.tactic == SideEnemyData.Tactic.TURRET or not me.is_free():
		return
	var left: float = profile.spawn.x - profile.patrol_range
	var right: float = profile.spawn.x + profile.patrol_range
	if me.x <= left:
		_patrol_direction = 1
	elif me.x >= right:
		_patrol_direction = -1
	intent.move_x = _patrol_direction


func _classic(sim: MatchSimulation, profile: SideEnemyData, me: FighterState, intent: Intent, offset: float) -> void:
	var strong: bool = profile.tactic == SideEnemyData.Tactic.HEAVY
	var ranged: bool = profile.tactic == SideEnemyData.Tactic.SHOOTER or profile.tactic == SideEnemyData.Tactic.TURRET
	if ranged and me.is_free():
		if profile.tactic == SideEnemyData.Tactic.SHOOTER and absf(offset) < profile.retreat_range:
			intent.move_x = -int(signf(offset))
			return
		if absf(offset) <= profile.attack_range:
			_attack(sim, intent, Intent.Command.SPECIAL, int(signf(offset)))
		return
	if absf(offset) > profile.attack_range:
		intent.move_x = int(signf(offset))
	elif profile.tactic == SideEnemyData.Tactic.SHIELD and sim.tick < _next_attack:
		intent.hold(Intent.Command.BLOCK)
	elif me.is_free():
		_attack(sim, intent, Intent.Command.HEAVY if strong else Intent.Command.LIGHT, int(signf(offset)), profile)


func _snipe(sim: MatchSimulation, fighter_index: int, profile: SideEnemyData, me: FighterState, intent: Intent, offset: float) -> void:
	var side: SideSimulation = sim as SideSimulation
	if absf(offset) < profile.retreat_range and me.is_free():
		intent.move_x = -int(signf(offset))
		return
	if not me.is_free() or sim.tick < _next_attack or absf(offset) > profile.attack_range:
		return
	intent.hold(Intent.Command.SPECIAL)
	if side != null and side.aim_ticks[fighter_index] >= Ticks.from_seconds(profile.aim_seconds):
		intent.press(Intent.Command.SPECIAL)
		_next_attack = sim.tick + Ticks.from_seconds(profile.attack_interval)


func _lob(sim: MatchSimulation, profile: SideEnemyData, me: FighterState, intent: Intent, offset: float) -> void:
	if absf(offset) < profile.retreat_range and me.is_free():
		intent.move_x = -int(signf(offset))
		return
	if absf(offset) <= profile.attack_range and me.is_free():
		_attack(sim, intent, Intent.Command.HEAVY, int(signf(offset)), profile)
	elif absf(offset) > profile.attack_range:
		intent.move_x = int(signf(offset))


func _leap(sim: MatchSimulation, profile: SideEnemyData, me: FighterState, rival: FighterState, intent: Intent, offset: float) -> void:
	if me.is_airborne():
		intent.move_x = int(signf(offset))
		if absf(offset) <= profile.attack_range and me.y > rival.y and not me.is_active():
			intent.press(Intent.Command.LIGHT)
		return
	if not me.is_free():
		return
	var point: Vector2 = _jump_point(profile, me, rival)
	if is_finite(point.x) and sim.tick >= _next_jump and absf(point.x - me.x) > POINT_REACHED:
		intent.move_x = int(signf(point.x - me.x))
		intent.press(Intent.Command.JUMP)
		_next_jump = sim.tick + Ticks.from_seconds(profile.jump_cooldown)
		return
	_classic(sim, profile, me, intent, offset)


func _jump_point(profile: SideEnemyData, me: FighterState, rival: FighterState) -> Vector2:
	var best: Vector2 = Vector2(INF, INF)
	for point in profile.jump_points:
		if absf(point.x - me.x) <= POINT_REACHED:
			continue
		if not is_finite(best.x) or absf(point.x - rival.x) < absf(best.x - rival.x):
			best = point
	return best


func _channel(sim: MatchSimulation, profile: SideEnemyData, me: FighterState, intent: Intent, offset: float) -> void:
	if absf(offset) < profile.retreat_range and me.is_free():
		intent.move_x = -int(signf(offset))
		return
	if absf(offset) <= profile.attack_range and me.is_free() and sim.tick >= _next_attack:
		intent.move_x = 0
		intent.press(Intent.Command.POWER)
		_next_attack = sim.tick + Ticks.from_seconds(profile.attack_interval)
	elif absf(offset) > profile.attack_range:
		intent.move_x = int(signf(offset))


func _attack(sim: MatchSimulation, intent: Intent, command: Intent.Command, direction: int, profile: SideEnemyData = data) -> void:
	if sim.tick < _next_attack:
		return
	intent.move_x = direction
	intent.press(command)
	_next_attack = sim.tick + Ticks.from_seconds(profile.attack_interval)
