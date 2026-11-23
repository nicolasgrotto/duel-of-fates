extends Node

const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const Lights := preload("res://tools/inspect/capture/lights.gd")
const Sets := preload("res://tools/inspect/capture/sets.gd")
const Q12 := preload("res://tools/inspect/capture/q12.gd")
const EV := preload("res://tools/inspect/capture/ev.gd")
const IA20 := preload("res://tools/inspect/capture/ia20.gd")
const Finishers := preload("res://tools/inspect/capture/finisher.gd")
const Ghost := preload("res://tools/inspect/capture/ghost.gd")
const Arms := preload("res://tools/inspect/capture/arms.gd")
const OUTPUT_ROOT: String = "res://build/inspect"
const MANIFEST: String = "manifest.json"
const SAVE_PATH: String = "user://inspect_progress.cfg"
const DEFAULT_SEED: int = 7
const DEFAULT_LIGHTS: PackedStringArray = [Lights.NEUTRAL, Lights.REFINERY]
const SETS: PackedStringArray = ["q12", "ev", "ia20", "screen", "layers", "leftovers", "blade", "live", "finisher", "ghost", "arms"]
const Q12_SETS: PackedStringArray = ["q12", "screen", "layers", "leftovers", "blade"]
const RESOLUTIONS: Dictionary = {"720p": Vector2i(1280, 720), "1080p": Vector2i(1920, 1080)}
const DEFAULT_RESOLUTIONS: PackedStringArray = ["720p", "1080p"]
const RESIZE_FRAMES: int = 4
const FIXED_DELTA: float = 1.0 / 60.0
const WARMUP_FRAMES: int = 3
const EXIT_USAGE: int = 2
const EXIT_FIXED_FPS: int = 3
const EXIT_MISSING: int = 4
const NO_CLOTH_DECLARATION: float = -1.0


func _ready() -> void:
	_isolate()
	get_tree().current_scene = null
	_run.call_deferred()


func _isolate() -> void:
	SaveService.path = SAVE_PATH
	Settings.fighter_intros = false
	Settings.final_blow_replay = false
	Settings.show_finishers = true
	Settings.reduced_effects = false
	Settings.difficulty = &"hard"
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), true)


func _run() -> void:
	var options: Dictionary = _parse(OS.get_cmdline_user_args())
	if options.is_empty():
		printerr("usage: -- ids=<id|P18|P6|PA|PS,...> out=<run> [light=neutral,refinery,citadel] [seed=7] [set=q12,ev,ia20,screen,layers,leftovers,blade,live,finisher,ghost,arms] [res=720p,1080p] [synthetic=1] [costume=1]")
		get_tree().quit(EXIT_USAGE)
		return
	for frame in WARMUP_FRAMES:
		await get_tree().process_frame
	if not is_equal_approx(get_process_delta_time(), FIXED_DELTA):
		printerr("inspect capture needs a fixed step: run Godot with --fixed-fps 60")
		get_tree().quit(EXIT_FIXED_FPS)
		return
	var root: String = ProjectSettings.globalize_path(OUTPUT_ROOT.path_join(options["out"]))
	var sets: PackedStringArray = options["sets"]
	EV.only = options["only"]
	var images: Array[Dictionary] = []
	var live: Dictionary = {}
	var duels: Dictionary = {}
	var lives: Dictionary = {}
	var finishers: Dictionary = {}
	var ghosts: Dictionary = {}
	var arms: Dictionary = {}
	var missing: int = 0
	for light: String in options["lights"]:
		var stage: Stage = Stage.new(get_tree(), light, options["seed"])
		stage.costume = options["costume"]
		stage.record_layers = sets.has("layers")
		stage.record_leftovers = sets.has("leftovers")
		stage.record_blade = sets.has("blade")
		live[light] = {}
		duels[light] = {}
		lives[light] = {}
		finishers[light] = {}
		ghosts[light] = {}
		arms[light] = {}
		for id: String in options["ids"]:
			var _held: CharacterData = _declare_cloth(StringName(id), options["cloth"])
			var relative: String = light.path_join(id)
			var folder: String = root.path_join(relative)
			DirAccess.make_dir_recursive_absolute(folder)
			if _wants_q12(sets):
				var entries: Array[Dictionary] = await _capture_q12(stage, StringName(id), folder, relative, options["resolutions"])
				for entry in entries:
					entry["light"] = light
					entry["id"] = id
					missing += int(entry.has("missing"))
					print("%s %s %s frame=%s" % [light, id, entry["pose"], entry.get("frame", "-")])
				images.append_array(entries)
			if sets.has("ev"):
				var result: Dictionary = await EV.new().capture(stage, StringName(id), folder.path_join("ev"), relative.path_join("ev"))
				live[light][id] = result
				print("%s %s ev: %d reached, %d unreachable %s" % [light, id, result["reached"].size(), result["unreachable"].size(), str(result["unreachable"])])
			if sets.has("ia20"):
				var summary: Dictionary = await IA20.new().capture(stage, StringName(id), folder, relative)
				duels[light][id] = summary
				print("%s %s ia20: %d ticks sha256 %s" % [light, id, summary["ticks"], summary["sha256"]])
			if sets.has("live"):
				var live_summary: Dictionary = await IA20.new(true).capture(stage, StringName(id), folder, relative)
				lives[light][id] = live_summary
				print("%s %s live: %d ticks sha256 %s" % [light, id, live_summary["ticks"], live_summary["sha256"]])
			if sets.has("finisher"):
				var finishers_capture: Finishers = Finishers.new()
				finishers_capture.wanted = options["finish"]
				var finisher: Dictionary = await finishers_capture.capture(stage, StringName(id), folder.path_join("finisher"), relative.path_join("finisher"))
				finishers[light][id] = finisher
				print("%s %s finisher %s: victim %s, executor %s" % [light, id, finisher["weapon"], finisher.get("victim", {}).get("kind", "-"), finisher.get("executor", {}).get("kind", "-")])
			if sets.has("ghost"):
				var ghost: Dictionary = await Ghost.new(options["synthetic"]).capture(stage, StringName(id), folder.path_join("ghost"), relative.path_join("ghost"))
				ghosts[light][id] = ghost
				print("%s %s ghost: %d scenarios" % [light, id, ghost["scenarios"].size()])
			if sets.has("arms"):
				var measured: Dictionary = await Arms.new().capture(stage, StringName(id), folder.path_join("arms"), relative.path_join("arms"))
				arms[light][id] = measured
				print("%s %s arms: %d scenarios" % [light, id, measured["scenarios"].size()])
	_write_manifest(root, options, images, {"ev": live, "ia20": duels, "live": lives, "finisher": finishers, "ghost": ghosts, "arms": arms})
	print("inspect capture done: %d images, %d missing, in %s" % [images.size() - missing, missing, root])
	get_tree().quit(EXIT_MISSING if missing > 0 else OK)


func _wants_q12(sets: PackedStringArray) -> bool:
	for name in Q12_SETS:
		if sets.has(name):
			return true
	return false


func _capture_q12(stage: Stage, id: StringName, folder: String, relative: String, resolutions: PackedStringArray) -> Array[Dictionary]:
	if resolutions.is_empty():
		stage.screen_size = ""
		return await Q12.new().capture(stage, id, folder, relative)
	var merged: Array[Dictionary] = []
	for size in resolutions:
		await _resize_window(RESOLUTIONS[size])
		stage.screen_size = size
		var entries: Array[Dictionary] = await Q12.new().capture(stage, id, folder, relative)
		if merged.is_empty():
			merged = entries
			continue
		for index in entries.size():
			if merged[index].has("screens") and entries[index].has("screens"):
				merged[index]["screens"].merge(entries[index]["screens"])
	return merged


func _resize_window(size: Vector2i) -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DisplayServer.window_set_size(size)
	DisplayServer.window_set_position(Vector2i.ZERO)
	for frame in RESIZE_FRAMES:
		await get_tree().process_frame


func _parse(args: PackedStringArray) -> Dictionary:
	var values: Dictionary = {"light": ",".join(DEFAULT_LIGHTS), "seed": str(DEFAULT_SEED), "set": SETS[0], "res": ",".join(DEFAULT_RESOLUTIONS)}
	for arg in args:
		var pair: PackedStringArray = arg.split("=", true, 1)
		if pair.size() == 2:
			values[pair[0]] = pair[1]
	var sets: PackedStringArray = String(values["set"]).split(",", false)
	if not values.has("ids") or not values.has("out") or sets.is_empty():
		return {}
	for name in sets:
		if not SETS.has(name):
			return {}
	var lights: PackedStringArray = String(values["light"]).split(",", false)
	for light in lights:
		if not Lights.NAMES.has(light):
			return {}
	var ids: PackedStringArray = Sets.expand(String(values["ids"]).split(",", false))
	for id in ids:
		if not Sets.exists(id):
			printerr("unknown character: " + id)
			return {}
	var resolutions: PackedStringArray = []
	if sets.has("screen"):
		resolutions = String(values["res"]).split(",", false)
		for size in resolutions:
			if not RESOLUTIONS.has(size):
				return {}
	var cloth: float = float(values.get("cloth", str(NO_CLOTH_DECLARATION)))
	return {"ids": ids, "out": values["out"], "lights": lights, "seed": int(values["seed"]), "sets": sets, "resolutions": resolutions, "synthetic": values.get("synthetic", "0") == "1", "cloth": cloth, "finish": values.get("finish", "split"), "costume": int(values.get("costume", "0")), "only": PackedStringArray(values["only"].split(",")) if values.has("only") else PackedStringArray()}


func _declare_cloth(id: StringName, fraction: float) -> CharacterData:
	if Sets.is_protagonist(id):
		return null
	var data: CharacterData = load(CharacterRoster.path(id)) as CharacterData
	if fraction < 0.0 or data.art.body_frames == null:
		return data
	for spec: Dictionary in data.art.cloths:
		data.art.body_frames.painted_cloth[spec["name"]] = fraction
	return data


func _write_manifest(root: String, options: Dictionary, images: Array[Dictionary], extras: Dictionary) -> void:
	var grid: Array = []
	for image in images:
		if image.has("size"):
			grid = image["size"]
			break
	var manifest: Dictionary = {
		"tool": "tools/inspect/capture",
		"sha": _git(["rev-parse", "HEAD"]).strip_edges(),
		"sets": Array(options["sets"]),
		"lights": Array(options["lights"]),
		"characters": Array(options["ids"]),
		"seed": options["seed"],
		"grid": grid,
		"resolutions": Array(options["resolutions"]),
		"synthetic": options["synthetic"],
		"cloth": options["cloth"],
		"finish": options["finish"],
		"costume": options["costume"],
		"images": images,
	}
	for name: String in extras:
		if options["sets"].has(name):
			manifest[name] = extras[name]
	var file: FileAccess = FileAccess.open(root.path_join(MANIFEST), FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest, "\t", false) + "\n")
	file.close()


func _git(arguments: Array) -> String:
	var output: Array = []
	OS.execute("git", PackedStringArray(["-C", ProjectSettings.globalize_path("res://")] + arguments), output)
	return "" if output.is_empty() else String(output[0])
