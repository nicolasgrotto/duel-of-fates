class_name SideTickRunner
extends TickRunner


func begin(simulation: SideSimulation, inputs: Array[FighterController]) -> void:
	records = false
	intents.clear()
	for index in simulation.actor_count:
		intents.append(Intent.new())
	start(simulation, inputs)


func step_once() -> void:
	for index in controllers.size():
		controllers[index].produce(sim, index, intents[index])
	var side: SideSimulation = sim as SideSimulation
	side.advance(intents)
	for index in side.event_count:
		var event: CombatEvent = side.events[index]
		if event.type != CombatEvent.Type.DEATH:
			_react_to_rules(event)
		combat_event.emit(event)
	ticked.emit()
