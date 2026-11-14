extends RefCounted

const Sets := preload("res://tools/inspect/capture/sets.gd")
const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const EV := preload("res://tools/inspect/capture/ev.gd")
const Probe := preload("res://tools/inspect/capture/body_probe.gd")
const ArmProbe := preload("res://tools/inspect/capture/arm_probe.gd")
const BODY_KEYS: PackedStringArray = ["state_category", "frame_category", "key_distance", "torso_delta", "points", "elbow"]

var _probe: ArmProbe = ArmProbe.new()


func capture(stage: Stage, hero_id: StringName, folder: String, relative: String) -> Dictionary:
	var hero: CharacterData = Sets.character(hero_id)
	var rival: CharacterData = CharacterRoster.character(Stage.RIVAL)
	var scenarios: Dictionary = {}
	DirAccess.make_dir_recursive_absolute(folder)
	for scenario in EV.new().scenarios(hero, rival):
		if not scenario.has("unavailable"):
			scenarios[scenario["id"]] = await _play(stage, hero_id, scenario, folder, relative)
	return {"scenarios": scenarios}


func _play(stage: Stage, hero_id: StringName, scenario: Dictionary, folder: String, relative: String) -> Dictionary:
	await stage.open(hero_id, scenario["distance"], false, scenario["finishing"])
	var setup: Callable = scenario["setup"]
	if setup.is_valid():
		setup.call(stage.screen.sim)
	var bout: ExhibitionBout = ExhibitionBout.new()
	bout.cues = scenario["cues"]
	var controllers: Array[FighterController] = [ChoreographyController.new(bout, EV.HERO), ChoreographyController.new(bout, EV.RIVAL)]
	stage.use_controllers(controllers)
	var name: String = scenario["id"] + ".jsonl"
	var file: FileAccess = FileAccess.open(folder.path_join(name), FileAccess.WRITE)
	for tick in scenario["ticks"]:
		await stage.tick()
		file.store_line(JSON.stringify(row(stage, hero_id, tick, _probe)))
	file.close()
	await stage.close()
	return {"file": relative.path_join(name), "ticks": scenario["ticks"]}


static func row(stage: Stage, hero_id: StringName, tick: int, probe: ArmProbe) -> Dictionary:
	var body: Dictionary = Probe.body(stage)
	var entry: Dictionary = {"tick": tick, "state": FighterState.State.keys()[stage.subject().state], "frame": stage.frame_name()}
	for key in BODY_KEYS:
		if body.has(key):
			entry[key] = body[key]
	entry["arms"] = probe.measure(stage, hero_id)
	return entry

