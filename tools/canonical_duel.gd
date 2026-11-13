extends SceneTree

const CONFIG_PATH: String = "res://data/balance/combat_config.tres"
const CHARACTER_PATH: String = "res://data/characters/%s/%s.tres"
const DIFFICULTY_PATH: String = "res://data/balance/ai/difficulty_%s.tres"


func _initialize() -> void:
	var options: Dictionary = _parse_options({
		"p1": "guardian",
		"p2": "shadow",
		"seed": "7",
		"difficulty": "hard",
		"every": "600",
		"out": "res://build/canonical/duel.txt",
	})
	var characters: Array[CharacterData] = [CharacterResolver.resolve(load(CHARACTER_PATH % [options["p1"], options["p1"]])), CharacterResolver.resolve(load(CHARACTER_PATH % [options["p2"], options["p2"]]))]
	var difficulty: AiDifficultyData = load(DIFFICULTY_PATH % options["difficulty"])
	var duel: HeadlessDuel = HeadlessDuel.new(load(CONFIG_PATH), characters, [difficulty, difficulty], int(options["seed"]))
	var text: String = _play(duel, int(options["every"]))
	var path: String = ProjectSettings.globalize_path(options["out"])
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	print("Canonical duel: %s ticks %d sha256 %s" % [path, duel.sim.tick, CanonicalState.digest(text)])
	quit()


func _play(duel: HeadlessDuel, every: int) -> String:
	var sections: PackedStringArray = []
	var max_ticks: int = Ticks.from_seconds(HeadlessDuel.MAX_SECONDS)
	while duel.sim.phase != MatchSimulation.Phase.OVER and duel.sim.tick < max_ticks:
		for i in duel.controllers.size():
			duel.controllers[i].produce(duel.sim, i, duel.intents[i])
		duel.sim.step(duel.intents[0], duel.intents[1])
		if duel.sim.tick % every == 0:
			sections.append(_section(duel.sim))
	sections.append(_section(duel.sim))
	return "".join(sections)


func _section(sim: MatchSimulation) -> String:
	return "# tick %d\n%s" % [sim.tick, CanonicalState.of_match(sim)]


func _parse_options(defaults: Dictionary) -> Dictionary:
	var options: Dictionary = defaults.duplicate()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for i in args.size() - 1:
		if args[i].begins_with("--"):
			options[args[i].substr(2)] = args[i + 1]
	return options
