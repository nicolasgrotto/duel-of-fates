extends RefCounted

const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const Layers := preload("res://tools/inspect/capture/layers.gd")
const SECONDS: float = 20.0
const DISTANCE: float = 200.0
const LOG_FILE: String = "ia20.jsonl"
const LIVE_FILE: String = "live.jsonl"
const ARM_SIDES: PackedStringArray = ["front", "back"]

var live: bool = false


func _init(with_live: bool = false) -> void:
	live = with_live


func capture(stage: Stage, hero_id: StringName, folder: String, relative: String) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(folder)
	await stage.open(hero_id, DISTANCE, true)
	var name: String = LIVE_FILE if live else LOG_FILE
	var file: FileAccess = FileAccess.open(folder.path_join(name), FileAccess.WRITE)
	var ticks: int = Ticks.from_seconds(SECONDS)
	var states: Dictionary = {}
	var digest: HashingContext = HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	for tick in ticks:
		await stage.tick()
		var row: Dictionary = _row(stage, tick)
		if live:
			row["live"] = _live(stage)
		var line: String = JSON.stringify(row) + "\n"
		file.store_string(line)
		digest.update(line.to_utf8_buffer())
		var state: String = FighterState.State.keys()[stage.subject().state]
		states[state] = states.get(state, 0) + 1
	file.close()
	var sim: MatchSimulation = stage.screen.sim
	var summary: Dictionary = {
		"file": relative.path_join(name),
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


func _live(stage: Stage) -> Dictionary:
	var rig: FighterRig = stage.subject_view().rig
	var points: Dictionary = stage.subject_points()
	var key: PackedFloat32Array = BodyFrameSet.key_from(rig._bones)
	var pieces: PackedStringArray = []
	for item: Dictionary in Layers.rig_items(rig):
		if item["group"] != "frame":
			pieces.append(item["name"])
	var entry: Dictionary = {
		"state_category": String(BodyFrameSet.category_for(stage.subject())),
		"points": points,
		"elbow": _elbow_branches(points),
		"pieces": pieces,
		"outside": Layers.outside(Layers.pieces(stage.subject_view())),
	}
	var drawn: DrawnBody = rig._drawn
	if drawn == null:
		return entry
	var nearest: Array = _nearest(drawn.frame_set, key)
	entry["nearest"] = nearest
	if drawn.showing():
		var frame: BodyFrame = drawn.frame_set.frames[drawn.current]
		entry["frame_category"] = String(frame.id).rstrip("0123456789").trim_suffix("_")
		entry["key_distance"] = snappedf(BodyFrameSet.distance(key, frame.key), 0.0001)
		entry["torso_delta"] = snappedf(rad_to_deg(absf(angle_difference(key[0], frame.key[0]))), 0.01)
	return entry


func _nearest(frames: BodyFrameSet, key: PackedFloat32Array) -> Array:
	var best: int = -1
	var best_distance: float = INF
	for index in frames.frames.size():
		var candidate: float = BodyFrameSet.distance(key, frames.frames[index].key)
		if candidate < best_distance:
			best = index
			best_distance = candidate
	return [String(frames.frames[best].id), snappedf(best_distance, 0.0001)] if best >= 0 else []


func _elbow_branches(points: Dictionary) -> Dictionary:
	var branches: Dictionary = {}
	for side in ARM_SIDES:
		var shoulder: Vector2 = _vector(points["shoulder_" + side])
		var elbow: Vector2 = _vector(points["elbow_" + side])
		var hand: Vector2 = _vector(points["hand_" + side])
		branches[side] = signi(roundi((hand - shoulder).cross(elbow - shoulder) * 100.0))
	return branches


func _vector(point: Array) -> Vector2:
	return Vector2(point[0], point[1])
