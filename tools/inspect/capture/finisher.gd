extends RefCounted

const Sets := preload("res://tools/inspect/capture/sets.gd")
const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const EV := preload("res://tools/inspect/capture/ev.gd")
const Probe := preload("res://tools/inspect/capture/body_probe.gd")
const ROLES: Dictionary = {"finisher_victim": "victim", "finisher_executor": "executor"}
const SAMPLE_EVERY: int = 6
const SAMPLE_TICKS: int = 150
const SEED_ATTEMPTS: int = 8
const HEAD_ATTEMPTS: int = 32
const HEAD: String = "head"
const SPLIT: String = "split"

var wanted: String = SPLIT


func capture(stage: Stage, hero_id: StringName, folder: String, relative: String) -> Dictionary:
	var hero: CharacterData = Sets.character(hero_id)
	var rival: CharacterData = CharacterRoster.character(Stage.RIVAL)
	var result: Dictionary = {"weapon": WeaponData.Kind.keys()[hero.weapon.kind]}
	for scenario in EV.new().scenarios(hero, rival):
		var role: String = ROLES.get(scenario["id"], "")
		if role != "" and not scenario.has("unavailable"):
			if _target_kind(role) != "" and _needs_forward_heavy():
				scenario = _with_forward_heavy(scenario)
			result[role] = await _until_split(stage, hero_id, scenario, folder.path_join(role), relative.path_join(role), role)
	return result


func _until_split(stage: Stage, hero_id: StringName, scenario: Dictionary, folder: String, relative: String, role: String) -> Dictionary:
	var base: int = stage.seed_value
	var tried: Array[String] = []
	var played: Dictionary = {}
	var target: String = _target_kind(role)
	for attempt in HEAD_ATTEMPTS if wanted == HEAD or target != "" else SEED_ATTEMPTS:
		stage.seed_value = base + attempt
		played = await _play(stage, hero_id, scenario, folder, relative)
		played["seed"] = stage.seed_value
		tried.append(played["kind"])
		if (played["kind"] == target) if target != "" else _satisfied(played):
			break
	stage.seed_value = base
	played["tried"] = tried
	played["split"] = _has_split(played)
	return played


static func _spend_slow_motion(stage: Stage) -> void:
	var runner: TickRunner = stage.screen._runner
	runner._slow_left = maxf(runner._slow_left - Ticks.DELTA, 0.0)


func _needs_forward_heavy() -> bool:
	var entry: FinisherEntry = Finisher.catalog().find(StringName(wanted))
	if entry == null:
		return false
	var kinds: Array[MoveData.Kind] = entry.requirements.move_kinds
	return not kinds.is_empty() and not kinds.has(MoveData.Kind.HEAVY) and kinds.has(MoveData.Kind.FORWARD_HEAVY)


static func _with_forward_heavy(scenario: Dictionary) -> Dictionary:
	var copy: Dictionary = scenario.duplicate()
	var cues: Array[ExhibitionCue] = [EV.new()._cue(EV.HERO, EV.LEAD_IN, Intent.Command.HEAVY, 1, 2)]
	copy["cues"] = cues
	return copy


func _target_kind(role: String) -> String:
	if role != "executor" or wanted == HEAD or wanted == SPLIT:
		return ""
	return wanted.to_upper()


func _satisfied(played: Dictionary) -> bool:
	if wanted != HEAD:
		return _has_split(played)
	var kind: int = Finisher.Kind.keys().find(String(played["kind"]))
	var motion: FinisherMotion = FinisherMotion.for_kind(kind) if kind > 0 else null
	return motion != null and motion.reaction != null and motion.reaction.head_at >= 0.0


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
		_spend_slow_motion(stage)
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
			samples.append({"age": age, "file": relative.path_join(file), "rigs": Probe.rigs(stage)})
		if age >= SAMPLE_TICKS:
			break
	await stage.close()
	return {"started": started, "kind": kind, "samples": samples}


func _victim(stage: Stage) -> int:
	for fighter: FighterState in stage.screen.sim.fighters:
		if fighter.finisher_kind != Finisher.Kind.NONE:
			return fighter.index
	return -1
