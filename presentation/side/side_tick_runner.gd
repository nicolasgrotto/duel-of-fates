class_name SideTickRunner
extends TickRunner


func begin(simulation: SideSimulation, inputs: Array[FighterController]) -> void:
	records = false
	intents.clear()
	for index in simulation.actor_count:
		intents.append(Intent.new())
	start(simulation, inputs)


func step_once() -> void:
	var side: SideSimulation = sim as SideSimulation
	for index in controllers.size():
		if side.combatant_active(index):
			controllers[index].produce(sim, index, intents[index])
		else:
			intents[index].clear()
	side.advance(intents)
	advance_objective(side, objective)
	for index in side.event_count:
		var event: CombatEvent = side.events[index]
		if event.type != CombatEvent.Type.DEATH or side.boss_engaged:
			_react_to_rules(event)
		combat_event.emit(event)
	ticked.emit()
