extends RefCounted

const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const Layers := preload("res://tools/inspect/capture/layers.gd")
const ARM_SIDES: PackedStringArray = ["front", "back"]


static func body(stage: Stage) -> Dictionary:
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
		"elbow": elbow_branches(points),
		"pieces": pieces,
		"outside": Layers.outside(Layers.pieces(stage.subject_view())),
	}
	var drawn: DrawnBody = rig._drawn
	if drawn == null:
		return entry
	entry["nearest"] = nearest(drawn.frame_set, key)
	entry["by_category"] = nearest_by_category(drawn.frame_set, key)
	entry["key"] = Array(key).map(func(value: float) -> float: return snappedf(value, 0.0001))
	if drawn.showing():
		var frame: BodyFrame = drawn.frame_set.frames[drawn.current]
		entry["frame_category"] = frame_category(frame.id)
		entry["key_distance"] = snappedf(BodyFrameSet.distance(key, frame.key), 0.0001)
		entry["torso_delta"] = snappedf(rad_to_deg(absf(angle_difference(key[0], frame.key[0]))), 0.01)
	return entry


static func frame_category(id: StringName) -> String:
	return String(id).rstrip("0123456789").trim_suffix("_")


static func nearest(frames: BodyFrameSet, key: PackedFloat32Array) -> Array:
	var best: int = -1
	var best_distance: float = INF
	for index in frames.frames.size():
		var candidate: float = BodyFrameSet.distance(key, frames.frames[index].key)
		if candidate < best_distance:
			best = index
			best_distance = candidate
	return [String(frames.frames[best].id), snappedf(best_distance, 0.0001)] if best >= 0 else []


static func nearest_by_category(frames: BodyFrameSet, key: PackedFloat32Array) -> Dictionary:
	var found: Dictionary = {}
	for frame: BodyFrame in frames.frames:
		var category: String = frame_category(frame.id)
		var candidate: float = snappedf(BodyFrameSet.distance(key, frame.key), 0.0001)
		if candidate < float(found.get(category, INF)):
			found[category] = candidate
	return found


static func elbow_branches(points: Dictionary) -> Dictionary:
	var branches: Dictionary = {}
	for side in ARM_SIDES:
		var shoulder: Vector2 = _vector(points["shoulder_" + side])
		var elbow: Vector2 = _vector(points["elbow_" + side])
		var hand: Vector2 = _vector(points["hand_" + side])
		branches[side] = signi(roundi((hand - shoulder).cross(elbow - shoulder) * 100.0))
	return branches


static func rigs(stage: Stage) -> Array[Dictionary]:
	var known: Dictionary = roles(stage)
	var found: Array[Dictionary] = []
	_collect(stage.screen, known, found)
	return found


static func roles(stage: Stage) -> Dictionary:
	var known: Dictionary = {}
	for view: FighterView in stage.screen._views:
		known[view.rig] = "f%d" % view.fighter.index
		var player: FinisherPlayer = view._finisher
		if player == null:
			continue
		if player.half != null:
			known[player.half] = "f%d:half" % view.fighter.index
		for index in player.sides.size():
			known[player.sides[index]] = "f%d:side%d" % [view.fighter.index, index]
	return known


static func _collect(node: Node, known: Dictionary, found: Array[Dictionary]) -> void:
	for child in node.get_children():
		if child is FighterRig:
			var rig: FighterRig = child
			if rig.is_visible_in_tree():
				var pieces: PackedStringArray = []
				for item: Dictionary in Layers.rig_items(rig):
					pieces.append(item["name"])
				found.append({"role": known.get(rig, "unknown"), "frame": rig.drawn_body_shown(), "category": String(rig.body_category), "pieces": pieces})
			continue
		_collect(child, known, found)


static func _vector(point: Array) -> Vector2:
	return Vector2(point[0], point[1])
