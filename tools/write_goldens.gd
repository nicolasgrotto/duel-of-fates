extends SceneTree

const TABLES_PATH: String = "res://tests/support/golden_tables.gd"
const CANONICAL_PATH: String = "res://tests/support/canonical_state.gd"


func _initialize() -> void:
	var options: Dictionary = _parse_options({"out": "res://tests/golden", "only": "all"})
	var tables: GDScript = load(TABLES_PATH)
	var out: String = options["out"]
	if options["only"] in ["all", "finishers"]:
		_write(tables, out.path_join("finishers.txt"), tables.finishers())
	if options["only"] in ["all", "mini_matrix"]:
		_write(tables, out.path_join("mini_matrix.txt"), tables.mini_matrix())
	if options["only"] in ["all", "characters"]:
		var texts: Dictionary = tables.characters()
		for name in texts:
			_write(tables, out.path_join("characters").path_join(name + ".txt"), texts[name])
	quit()


func _write(tables: GDScript, path: String, text: String) -> void:
	tables.write(path, text)
	print("Golden: %s sha256 %s" % [path, load(CANONICAL_PATH).digest(text)])


func _parse_options(defaults: Dictionary) -> Dictionary:
	var options: Dictionary = defaults.duplicate()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for i in args.size() - 1:
		if args[i].begins_with("--"):
			options[args[i].substr(2)] = args[i + 1]
	return options
