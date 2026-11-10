extends RefCounted

const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const EV := preload("res://tools/inspect/capture/ev.gd")
const Layers := preload("res://tools/inspect/capture/layers.gd")
const ROLES: Dictionary = {"finisher_victim": "victim", "finisher_executor": "executor"}
const SAMPLE_EVERY: int = 6
const SAMPLE_TICKS: int = 150
const SEED_ATTEMPTS: int = 8


func capture(stage: Stage, hero_id: StringName, folder: String, relative: String) -> Dictionary:
	var hero: CharacterData = CharacterRoster.character(hero_id)
	var rival: CharacterData = CharacterRoster.character(Stage.RIVAL)
	var result: Dictionary = {"weapon": WeaponData.Kind.keys()[hero.weapon.kind]}
	for scenario in EV.new().scenarios(hero, rival):
		var role: String = ROLES.get(scenario["id"], "")
		if role != "" and not scenario.has("unavailable"):
			result[role] = await _until_split(stage, hero_id, scenario, folder.path_join(role), relative.path_join(role))
	return result


func _until_split(stage: Stage, hero_id: StringName, scenario: Dictionary, folder: String, relative: String) -> Dictionary:
	var base: int = stage.seed_value
	var tried: Array[String] = []
	var played: Dictionary = {}
	for attempt in SEED_ATTEMPTS:
		stage.seed_value = base + attempt
		played = await _play(stage, hero_id, scenario, folder, relative)
		played["seed"] = stage.seed_value
		tried.append(played["kind"])
		if _has_split(played):
			break
	stage.seed_value = base
	played["tried"] = tried
	played["split"] = _has_split(played)
	return played


func _has_split(played: Dictionary) -> bool:
	for sample: Dictionary in played["samples"]:
		for rig: Dictionary in sample["rigs"]:
			if String(rig["role"]).contains(":"):
				return true
	return false


func _play(stage: Stage, hero_id: StringName, scenario: Dictionary, folder: String, relative: String) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(folder)
	await stage.open(hero_id, scenario["distance"], false, scenario["finishing"])
	var setup: Callable = scenario["setup"]
	if setup.is_valid():
		setup.call(stage.screen.sim)
	var bout: ExhibitionBout = ExhibitionBout.new()
	bout.cues = scenario["cues"]
	var controllers: Array[FighterController] = [ChoreographyController.new(bout, EV.HERO), ChoreographyController.new(bout, EV.RIVAL)]
	stage.use_controllers(controllers)
	var started: int = -1
	var samples: Array[Dictionary] = []
	var kind: String = "NONE"
	for tick in scenario["ticks"] + SAMPLE_TICKS:
		await stage.tick()
		var victim: int = _victim(stage)
		if started < 0 and victim >= 0:
			started = tick
			kind = Finisher.Kind.keys()[stage.screen.sim.fighters[victim].finisher_kind]
		if started < 0:
			continue
		var age: int = tick - started
		if age % SAMPLE_EVERY == 0:
			var file: String = "%03d.png" % age
			stage.native_image().save_png(folder.path_join(file))
			samples.append({"age": age, "file": relative.path_join(file), "rigs": _rigs(stage)})
		if age >= SAMPLE_TICKS:
			break
	await stage.close()
	return {"started": started, "kind": kind, "samples": samples}


func _victim(stage: Stage) -> int:
	for fighter: FighterState in stage.screen.sim.fighters:
		if fighter.finisher_kind != Finisher.Kind.NONE:
			return fighter.index
	return -1


func _rigs(stage: Stage) -> Array[Dictionary]:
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
	var rigs: Array[Dictionary] = []
	_collect(stage.screen, known, rigs)
	return rigs


func _collect(node: Node, known: Dictionary, rigs: Array[Dictionary]) -> void:
	for child in node.get_children():
		if child is FighterRig:
			var rig: FighterRig = child
			if rig.is_visible_in_tree():
				var pieces: PackedStringArray = []
				for item: Dictionary in Layers.rig_items(rig):
					pieces.append(item["name"])
				rigs.append({"role": known.get(rig, "unknown"), "frame": rig.drawn_body_shown(), "category": String(rig.body_category), "pieces": pieces})
			continue
		_collect(child, known, rigs)
