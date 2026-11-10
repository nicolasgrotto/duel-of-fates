extends RefCounted

const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const SECONDS: float = 20.0
const DISTANCE: float = 200.0
const LOG_FILE: String = "ia20.jsonl"


func capture(stage: Stage, hero_id: StringName, folder: String, relative: String) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(folder)
	await stage.open(hero_id, DISTANCE, true)
	var file: FileAccess = FileAccess.open(folder.path_join(LOG_FILE), FileAccess.WRITE)
	var ticks: int = Ticks.from_seconds(SECONDS)
	var states: Dictionary = {}
	var digest: HashingContext = HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	for tick in ticks:
		await stage.tick()
		var line: String = JSON.stringify(_row(stage, tick)) + "\n"
		file.store_string(line)
		digest.update(line.to_utf8_buffer())
		var state: String = FighterState.State.keys()[stage.subject().state]
		states[state] = states.get(state, 0) + 1
	file.close()
	var sim: MatchSimulation = stage.screen.sim
	var summary: Dictionary = {
		"file": relative.path_join(LOG_FILE),
		"ticks": ticks,
		"sha256": digest.finish().hex_encode(),
		"states": states,
		"health": [sim.fighters[0].health, sim.fighters[1].health],
	}
	await stage.close()
	return summary


func _row(stage: Stage, tick: int) -> Dictionary:
	var sim: MatchSimulation = stage.screen.sim
	var row: Dictionary = {"tick": tick, "frame": stage.frame_name(), "category": String(stage.subject_view().rig.body_category)}
	for i in sim.fighters.size():
		var fighter: FighterState = sim.fighters[i]
		row["f%d" % i] = [
			FighterState.State.keys()[fighter.state],
			FighterState.Phase.keys()[fighter.move_phase],
			String(fighter.move.id) if fighter.move != null else "",
			snappedf(fighter.x, 0.001),
			snappedf(fighter.y, 0.001),
			snappedf(fighter.health, 0.001),
		]
	return row
