extends RefCounted

const Sets := preload("res://tools/inspect/capture/sets.gd")
const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const EV := preload("res://tools/inspect/capture/ev.gd")
const Layers := preload("res://tools/inspect/capture/layers.gd")
const Leftovers := preload("res://tools/inspect/capture/leftovers.gd")
const Probe := preload("res://tools/inspect/capture/body_probe.gd")
const RENDER_FOLDER: String = "renders"
const MAX_RENDERS: int = 3
const SETTLE_FRAMES: int = 2
const BACK_ARM_SWAP: PackedStringArray = ["forearm_back:forearm", "hand_back:hand", "SidearmView"]
const ACCESSORY_GROUPS: PackedStringArray = ["piece", "cloth"]
const BODY_DUPLICATE: String = "corpo duplicado"
const LAYER_ORDER: String = "ordem de desenho ou camada"
const RIG_PIECE: String = "peça do manequim"
const DUPLICATE_ACCESSORY: String = "acessório duplicado"
const AFTERIMAGE: String = "imagem residual"
const REFLECTION: String = "reflexo"
const EFFECT: String = "efeito"
const ANSWERS: PackedStringArray = ["neutral_body", "two_instances", "frame_and_mannequin", "layer_problem"]

var synthetic: bool = false
var _previous_z: Dictionary = {}
var _previous_shown: bool = false
var _held: int = 0


func _init(force_duplicate: bool = false) -> void:
	synthetic = force_duplicate


func capture(stage: Stage, hero_id: StringName, folder: String, relative: String) -> Dictionary:
	var hero: CharacterData = Sets.character(hero_id)
	var rival: CharacterData = CharacterRoster.character(Stage.RIVAL)
	var scenarios: Dictionary = {}
	DirAccess.make_dir_recursive_absolute(folder.path_join(RENDER_FOLDER))
	for scenario in EV.new().scenarios(hero, rival):
		if not scenario.has("unavailable"):
			scenarios[scenario["id"]] = await _play(stage, hero_id, scenario, folder, relative)
	return {"synthetic": synthetic, "scenarios": scenarios}


func _play(stage: Stage, hero_id: StringName, scenario: Dictionary, folder: String, relative: String) -> Dictionary:
	await stage.open(hero_id, scenario["distance"], false, scenario["finishing"], scenario.get("rival_id", Stage.RIVAL))
	var setup: Callable = scenario["setup"]
	if setup.is_valid():
		setup.call(stage.screen.sim)
	var bout: ExhibitionBout = ExhibitionBout.new()
	bout.cues = scenario["cues"]
	var controllers: Array[FighterController] = [ChoreographyController.new(bout, EV.HERO), ChoreographyController.new(bout, EV.RIVAL)]
	stage.use_controllers(controllers)
	_previous_z = {}
	_previous_shown = stage.subject_view().rig.drawn_body_shown()
	_held = 0
	var name: String = scenario["id"] + ".jsonl"
	var file: FileAccess = FileAccess.open(folder.path_join(name), FileAccess.WRITE)
	var answers: Dictionary = {}
	var classes: Dictionary = {}
	var renders: int = 0
	for tick in scenario["ticks"]:
		await stage.tick()
		if synthetic:
			_force_duplicate(stage)
		var row: Dictionary = _row(stage, tick)
		if _flagged(row) and renders < MAX_RENDERS:
			row["renders"] = await _render(stage, folder, relative, "%s_%03d" % [scenario["id"], tick])
			renders += 1
		file.store_line(JSON.stringify(row))
		for answer: String in ANSWERS:
			answers[answer] = int(answers.get(answer, 0)) + int(row["answers"][answer])
		for extra: Dictionary in row["extras"]:
			classes[extra["class"]] = int(classes.get(extra["class"], 0)) + 1
	file.close()
	await stage.close()
	return {"file": relative.path_join(name), "ticks": scenario["ticks"], "answers": answers, "classes": classes, "renders": renders}


func _force_duplicate(stage: Stage) -> void:
	var drawn: DrawnBody = stage.subject_view().rig._drawn
	if drawn == null or not drawn.showing():
		return
	for part: CanvasItem in drawn._parts:
		part.visible = not part.has_meta(&"severed")


func _row(stage: Stage, tick: int) -> Dictionary:
	var view: FighterView = stage.subject_view()
	var rig: FighterRig = view.rig
	var body: Dictionary = Probe.body(stage)
	var shown: bool = rig.drawn_body_shown()
	var swapped: bool = shown != _previous_shown
	_held = 0 if swapped else _held + 1
	_previous_shown = shown
	var layers: Array[Dictionary] = Layers.pieces(view)
	var depths: Dictionary = {}
	for layer in layers:
		depths[layer["node"]] = layer["z_total"]
	var changes: PackedStringArray = []
	for node: String in depths:
		if _previous_z.has(node) and _previous_z[node] != depths[node]:
			changes.append(node)
	_previous_z = depths
	var mannequin: PackedStringArray = _mannequin(rig) if shown else PackedStringArray()
	var instances: Array[Dictionary] = Probe.rigs(stage)
	var roles: PackedStringArray = []
	for instance in instances:
		roles.append(instance["role"])
	var extras: Array[Dictionary] = _extras(stage, layers, mannequin, roles, changes)
	var answers: Dictionary = {
		"neutral_body": shown and body.get("frame_category", "") == "guard" and body["state_category"] != "guard",
		"two_instances": _two_instances(roles, stage.subject().index),
		"frame_and_mannequin": not mannequin.is_empty(),
		"layer_problem": _unexpected(changes),
	}
	return {
		"tick": tick,
		"state": FighterState.State.keys()[stage.subject().state],
		"frame": stage.frame_name(),
		"state_category": body["state_category"],
		"frame_category": body.get("frame_category", ""),
		"key_distance": body.get("key_distance", -1.0),
		"by_category": body.get("by_category", {}),
		"key": body.get("key", []),
		"airborne": stage.subject().is_airborne(),
		"with_frame": body["pieces"] if shown else PackedStringArray(),
		"mannequin": mannequin,
		"swap": swapped,
		"held": _held,
		"rigs": roles,
		"layers": depths,
		"layer_changes": changes,
		"extras": extras,
		"answers": answers,
	}


func _mannequin(rig: FighterRig) -> PackedStringArray:
	var names: PackedStringArray = []
	if rig._drawn == null:
		return names
	for item: Dictionary in Layers.rig_items(rig):
		if rig._drawn._parts.has(item["item"]):
			names.append(item["name"])
	return names


func _extras(stage: Stage, layers: Array[Dictionary], mannequin: PackedStringArray, roles: PackedStringArray, changes: PackedStringArray) -> Array[Dictionary]:
	var extras: Array[Dictionary] = []
	for name in mannequin:
		extras.append({"node": name, "class": BODY_DUPLICATE})
	var index: int = stage.subject().index
	for role in roles:
		if role == "unknown" or (role == "f%d" % index and roles.count(role) > 1):
			extras.append({"node": role, "class": BODY_DUPLICATE})
		elif role.begins_with("f%d:" % index):
			extras.append({"node": role, "class": EFFECT})
	for layer in layers:
		if layer["outside"] and not mannequin.has(layer["node"]):
			extras.append({"node": layer["node"], "class": DUPLICATE_ACCESSORY if ACCESSORY_GROUPS.has(layer["group"]) else RIG_PIECE})
	for name in changes:
		if not BACK_ARM_SWAP.has(name):
			extras.append({"node": name, "class": LAYER_ORDER})
	var view: FighterView = stage.subject_view()
	if not view.afterimages._images.is_empty():
		extras.append({"node": "Afterimages", "class": AFTERIMAGE})
	if view.evade_glow.is_lit():
		extras.append({"node": "EvadeGlow", "class": EFFECT})
	if _reflection(stage) != null:
		extras.append({"node": "FighterReflection", "class": REFLECTION})
	return extras


func _two_instances(roles: PackedStringArray, index: int) -> bool:
	return roles.has("unknown") or roles.count("f%d" % index) > 1


func _unexpected(changes: PackedStringArray) -> bool:
	for name in changes:
		if not BACK_ARM_SWAP.has(name):
			return true
	return false


func _flagged(row: Dictionary) -> bool:
	for answer: String in ANSWERS:
		if row["answers"][answer]:
			return true
	return false


func _reflection(stage: Stage) -> FighterReflection:
	for reflection: FighterReflection in stage.screen._reflections:
		if reflection.view == stage.subject_view() and reflection.is_visible_in_tree():
			return reflection
	return null


func _render(stage: Stage, folder: String, relative: String, prefix: String) -> Dictionary:
	var view: FighterView = stage.subject_view()
	var rig: FighterRig = view.rig
	var viewport: SubViewport = (stage.screen._stage as PixelStage).viewport
	var items: Array[Dictionary] = Layers.rig_items(rig)
	var transparent: bool = viewport.transparent_bg
	view.set_process(false)
	viewport.transparent_bg = true
	var files: Dictionary = {}
	var hidden: Array[Node] = []
	Leftovers.isolate(viewport, rig, hidden)
	for item in items:
		item["item"].visible = item["item"] == rig._drawn
	files["frame"] = await _save(stage, folder, relative, prefix + "_frame.png")
	for item in items:
		item["item"].visible = item["item"] != rig._drawn
	files["rig"] = await _save(stage, folder, relative, prefix + "_rig.png")
	for item in items:
		item["item"].visible = true
	_restore(hidden)
	var effects: Array[Node] = [view.blade, view.afterimages, view.evade_glow]
	var reflection: FighterReflection = _reflection(stage)
	if reflection != null:
		effects.append(reflection)
	Leftovers.isolate_all(viewport, effects, hidden)
	files["effects"] = await _save(stage, folder, relative, prefix + "_effects.png")
	_restore(hidden)
	viewport.transparent_bg = transparent
	view.set_process(true)
	return files


func _save(stage: Stage, folder: String, relative: String, file: String) -> String:
	for frame in SETTLE_FRAMES:
		await RenderingServer.frame_post_draw
	stage.native_image().save_png(folder.path_join(RENDER_FOLDER).path_join(file))
	return relative.path_join(RENDER_FOLDER).path_join(file)


func _restore(hidden: Array[Node]) -> void:
	for node in hidden:
		node.visible = true
	hidden.clear()
