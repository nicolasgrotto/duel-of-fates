class_name EndlessOpsMode
extends BlasterOpsMode

var run: EndlessOpsRun
var checkpoint_path: String
var routed: bool = true


func _init(state: EndlessOpsRun, path: String = EndlessOpsCheckpoint.PATH) -> void:
	run = state
	checkpoint_path = path
	var fighter: CharacterData = CharacterRoster.character(run.character_id)
	var appearance: InfiltrationLook = InfiltrationLook.create(fighter, clampi(run.costume, 0, fighter.costumes.size() - 1), clampi(run.blade, 0, fighter.blade_colors.size() - 1))
	super(EndlessOpsBuilder.mission_for(run), fighter, EndlessOpsBuilder.equipment(run), true, appearance)
	exit_requested.connect(abandon)


func create_simulation() -> BlasterOpsSimulation:
	var sim: BlasterOpsSimulation = BlasterOpsSimulation.new(EndlessOpsBuilder.configuration(run), data.map, equipment, data)
	sim.player.health = minf(run.health, sim.operations.health)
	return sim


func finish(sim: InfiltrationSimulation) -> void:
	if sealed != null:
		return
	super.finish(sim)
	if run.tutorial:
		sealed.rating = 0
		result["rating"] = 0
	if run.complete(sim as BlasterOpsSimulation):
		_record_rewards()
		if routed:
			_return_to_route.call_deferred()


func _record_rewards() -> void:
	if run.tutorial:
		return
	for index in run.reward_indices():
		SaveService.unlock(EndlessOpsRun.CATALOG.rewards[index].unlock_key)


func abandon() -> void:
	run.abandon()
	if routed:
		_return_to_route.call_deferred()


func _return_to_route() -> void:
	SceneRouter.change(&"endless_operations", {"run": run, "checkpoint_path": checkpoint_path})
