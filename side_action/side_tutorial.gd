class_name SideTutorial
extends RefCounted

enum Step { MOVE, DOUBLE_JUMP, DROP, WALL_JUMP, DASH, HIT, GUARD, RETURN, EVADE, SHOVE, EXIT, COMPLETE }

const INSTRUCTIONS: PackedStringArray = [
	"SIDE_LEARN_MOVE", "SIDE_LEARN_JUMP", "SIDE_LEARN_DROP", "SIDE_LEARN_WALL",
	"SIDE_LEARN_DASH", "SIDE_LEARN_HIT", "SIDE_LEARN_GUARD", "SIDE_LEARN_RETURN",
	"SIDE_LEARN_EVADE", "SIDE_LEARN_SHOVE", "SIDE_LEARN_EXIT",
]
const ACTIONS: Array[StringName] = [
	&"p1_move_right", &"p1_jump", &"p1_jump", &"p1_jump", &"p1_dodge", &"p1_light_attack",
	&"p1_block", &"p1_block", &"p1_evade", &"p1_light_attack", &"p1_move_right",
]

var step: int = Step.MOVE


func observe(sim: SideSimulation) -> void:
	if _satisfied(sim):
		step += 1


func _satisfied(sim: SideSimulation) -> bool:
	match step:
		Step.MOVE:
			return sim.player.x - sim.level.start_position.x > sim.config.body_width
		Step.DROP:
			return sim.platform_drops > 0
		Step.DASH:
			return sim.player.is_air_dashing()
		Step.GUARD:
			return sim.player.state == FighterState.State.BLOCKING
		Step.EXIT, Step.COMPLETE:
			return false
	for i in sim.event_count:
		var event: CombatEvent = sim.events[i]
		match step:
			Step.DOUBLE_JUMP:
				if event.type == CombatEvent.Type.JUMP and event.source == 0 and event.amount == 2.0:
					return true
			Step.WALL_JUMP:
				if event.type == CombatEvent.Type.JUMP and event.source == 0 and event.amount == 3.0:
					return true
			Step.HIT:
				if event.type == CombatEvent.Type.HIT and event.source == 0:
					return true
			Step.RETURN:
				if event.type == CombatEvent.Type.BOLT_REFLECTED and event.source == 0 and not event.from_front:
					return true
			Step.EVADE:
				if event.type == CombatEvent.Type.EVADE_SUCCESS and event.target == 0:
					return true
			Step.SHOVE:
				if event.type == CombatEvent.Type.SHOVE and event.source == 0 and sim.level.enemies[event.target - 1].tactic == SideEnemyData.Tactic.SHIELD:
					return true
	return false
