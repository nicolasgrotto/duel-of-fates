class_name SideEnemyController
extends FighterController

var data: SideEnemyData
var _next_attack: int = 0


func _init(enemy_data: SideEnemyData) -> void:
	data = enemy_data


func produce(sim: MatchSimulation, fighter_index: int, intent: Intent) -> void:
	intent.clear()
	var me: FighterState = sim.fighters[fighter_index]
	var rival: FighterState = sim.opponent_of(me)
	if not me.is_alive() or not rival.is_alive():
		return
	var offset: float = rival.x - me.x
	if absf(offset) > data.sight_range or absf(me.y - rival.y) > data.vertical_range:
		return
	var strong: bool = data.tactic == SideEnemyData.Tactic.HEAVY
	var ranged: bool = data.tactic == SideEnemyData.Tactic.SHOOTER or data.tactic == SideEnemyData.Tactic.TURRET
	if ranged and me.is_free():
		if absf(offset) <= data.attack_range:
			_attack(sim, intent, Intent.Command.SPECIAL, int(signf(offset)))
		return
	if absf(offset) > data.attack_range:
		intent.move_x = int(signf(offset))
	elif data.tactic == SideEnemyData.Tactic.SHIELD and sim.tick < _next_attack:
		intent.hold(Intent.Command.BLOCK)
	elif me.is_free():
		_attack(sim, intent, Intent.Command.HEAVY if strong else Intent.Command.LIGHT, int(signf(offset)))


func _attack(sim: MatchSimulation, intent: Intent, command: Intent.Command, direction: int) -> void:
	if sim.tick < _next_attack:
		return
	intent.move_x = direction
	intent.press(command)
	_next_attack = sim.tick + Ticks.from_seconds(data.attack_interval)
