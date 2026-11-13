extends TestCase

const SIMULATION_ROOT: String = "res://simulation"
const PRESENTATION_TOKENS: Array[String] = ["MotionFamily", "FinisherStyle", "PoseSolver", "FinisherMotion", "PoseTrack", ".family", ".finisher_style"]
const KNOWN_READS: Dictionary = {}


func test_simulation_reads_no_presentation() -> void:
	var found: Dictionary = {}
	for path in _scripts(SIMULATION_ROOT):
		var tokens: Array[String] = _tokens_in(FileAccess.get_file_as_string(path))
		if not tokens.is_empty():
			found[path] = tokens
	for path in found:
		assert_eq(found[path], KNOWN_READS.get(path, []), "%s reads presentation" % path)
	for path in KNOWN_READS:
		assert_true(found.has(path), "%s no longer reads presentation: remove it from KNOWN_READS" % path)


func test_scanner_finds_a_planted_read() -> void:
	assert_eq(_tokens_in("var pose: PoseSolver\nvar style := character.finisher_style\n"), ["PoseSolver", ".finisher_style"] as Array[String])
	assert_eq(_tokens_in("var family_size: int = 0\n"), [] as Array[String])
	assert_eq(_tokens_in("var motion: FinisherMotion\nvar track: PoseTrack\n"), ["FinisherMotion", "PoseTrack"] as Array[String])


func _tokens_in(source: String) -> Array[String]:
	var tokens: Array[String] = []
	for token in PRESENTATION_TOKENS:
		var boundary: String = "" if token.begins_with(".") else "\\b"
		var pattern: RegEx = RegEx.create_from_string(boundary + token.replace(".", "\\.") + "\\b")
		if pattern.search(source) != null:
			tokens.append(token)
	return tokens


func _scripts(root: String) -> PackedStringArray:
	var paths: PackedStringArray = []
	var directory: DirAccess = DirAccess.open(root)
	for file_name in directory.get_files():
		if file_name.ends_with(".gd"):
			paths.append(root.path_join(file_name))
	for folder in directory.get_directories():
		paths.append_array(_scripts(root.path_join(folder)))
	return paths
