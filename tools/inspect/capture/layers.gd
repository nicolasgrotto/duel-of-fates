extends RefCounted

const ARM_PARTS: PackedStringArray = ["upper_arm", "forearm", "forearm_front"]
const HAND_PARTS: PackedStringArray = ["hand", "hand_open"]
const ALLOWED_GROUPS: PackedStringArray = ["frame", "arm", "hand", "hilt", "sidearm", "blaster", "marks", "effect"]


static func pieces(view: FighterView) -> Array[Dictionary]:
	var frame_shown: bool = view.rig.drawn_body_shown()
	var result: Array[Dictionary] = []
	for item: Dictionary in rig_items(view.rig):
		result.append(_entry(item["item"], view, item["name"], item["group"], frame_shown))
	for effect: CanvasItem in [view.blade, view.afterimages, view.evade_glow]:
		if effect != null and effect.is_visible_in_tree():
			result.append(_entry(effect, view, effect.get_class() if effect.get_script() == null else effect.get_script().get_global_name(), "effect", frame_shown))
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["z_total"] < b["z_total"] if a["z_total"] != b["z_total"] else a["node"] < b["node"])
	return result


static func outside(entries: Array[Dictionary]) -> PackedStringArray:
	var names: PackedStringArray = []
	for entry in entries:
		if entry["outside"]:
			names.append(entry["node"])
	return names


static func rig_items(rig: FighterRig) -> Array[Dictionary]:
	var names: Dictionary = {}
	for key: String in rig._sprites:
		names[rig._sprites[key]] = key
	var result: Array[Dictionary] = []
	_collect(rig, rig, names, result)
	return result


static func _collect(node: Node, rig: FighterRig, names: Dictionary, result: Array[Dictionary]) -> void:
	for child in node.get_children():
		if child is Skeleton2D or child is Bone2D:
			_collect(child, rig, names, result)
			continue
		if not child is CanvasItem or not shown(child):
			continue
		var name: String = _name(child, rig, names)
		result.append({"item": child, "name": name, "group": _group(child, name)})


static func shown(item: CanvasItem) -> bool:
	if item.is_inside_tree():
		return item.is_visible_in_tree()
	var node: Node = item
	while node != null:
		if node is CanvasItem and not (node as CanvasItem).visible:
			return false
		node = node.get_parent()
	return true


static func _name(item: Node, rig: FighterRig, names: Dictionary) -> String:
	if names.has(item):
		return names[item]
	if item is ClothStrip:
		var part: String = rig._cloth_part(item)
		return "cloth:" + (part if part != "" else String(item.name))
	return String(item.name) if item.get_script() == null else item.get_script().get_global_name()


static func _group(item: Node, name: String) -> String:
	if item is DrawnBody:
		return "frame"
	if item is HiltView:
		return "hilt"
	if item is SidearmView:
		return "sidearm"
	if item is CarriedBlasterView:
		return "blaster"
	if item is CutMarks:
		return "marks"
	var part: String = name.get_slice(":", 1)
	if ARM_PARTS.has(part):
		return "arm"
	if HAND_PARTS.has(part):
		return "hand"
	return "cloth" if item is ClothStrip else "piece"


static func _entry(item: CanvasItem, view: FighterView, name: String, group: String, frame_shown: bool) -> Dictionary:
	return {
		"node": name,
		"group": group,
		"z": item.z_index,
		"z_total": _total_z(item, view),
		"outside": frame_shown and not allowed(item, group),
	}


static func allowed(item: Node, group: String) -> bool:
	return ALLOWED_GROUPS.has(group) or (item is ClothStrip and (item as ClothStrip).painted_fraction > 0.0)


static func _total_z(item: CanvasItem, view: FighterView) -> int:
	if not view.is_ancestor_of(item):
		return item.z_index
	var total: int = 0
	var node: Node = item
	while node != null and node != view:
		if node is CanvasItem:
			total += (node as CanvasItem).z_index
			if not (node as CanvasItem).z_as_relative:
				return total
		node = node.get_parent()
	return total
