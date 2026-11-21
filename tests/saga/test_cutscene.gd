extends TestCase

const TEST_SCENE: CutsceneData = preload("res://data/cutscenes/cutscene_test.tres")
const STRINGS: String = "res://localization/strings.csv"


class Calls:
	var count: int = 0
	var routes: Array[StringName] = []
	var params: Array[Dictionary] = []

	func hit() -> void:
		count += 1

	func change(screen: StringName, values: Dictionary = {}) -> void:
		routes.append(screen)
		params.append(values)


func _keys() -> Dictionary:
	var keys: Dictionary = {}
	var file: FileAccess = FileAccess.open(STRINGS, FileAccess.READ)
	file.get_csv_line()
	while not file.eof_reached():
		var line: PackedStringArray = file.get_csv_line()
		if line.size() >= 3 and not line[1].is_empty() and not line[2].is_empty():
			keys[line[0]] = true
	return keys


func test_scene_data_has_textures_and_translated_captions() -> void:
	var keys: Dictionary = _keys()
	assert_false(TEST_SCENE.panels.is_empty())
	for panel in TEST_SCENE.panels:
		assert_false(panel.layers.is_empty())
		for texture in panel.layers:
			assert_true(texture != null)
		assert_eq(panel.parallax.size(), panel.layers.size())
		assert_true(keys.has(panel.caption_key), panel.caption_key)
	for key in ["CUTSCENE_NEXT", "CUTSCENE_SKIP"]:
		assert_true(keys.has(key), key)


func test_skipping_calls_the_callback_exactly_once() -> void:
	var calls: Calls = Calls.new()
	var player: CutscenePlayer = CutscenePlayer.new()
	player.start(TEST_SCENE, calls.hit, false)
	for i in 120:
		player.tick(1.0 / 60.0, true)
	player.skip()
	player.advance()
	player.tick(1.0, true)
	assert_true(player.finished)
	assert_eq(calls.count, 1)


func test_panels_advance_by_time_and_by_confirm() -> void:
	var calls: Calls = Calls.new()
	var player: CutscenePlayer = CutscenePlayer.new()
	player.start(TEST_SCENE, calls.hit, false)
	player.advance()
	assert_eq(player.index, 1)
	player.tick(TEST_SCENE.panels[1].seconds + 0.01, false)
	assert_eq(player.index, 2)
	player.advance()
	assert_true(player.finished)
	assert_eq(calls.count, 1)


func test_reduced_effects_keep_the_camera_still() -> void:
	var calm: CutscenePlayer = CutscenePlayer.new()
	calm.start(TEST_SCENE, Callable(), true)
	var moving: CutscenePlayer = CutscenePlayer.new()
	moving.start(TEST_SCENE, Callable(), false)
	var first: Vector2 = calm.camera()
	for i in 120:
		calm.tick(1.0 / 60.0, false)
		moving.tick(1.0 / 60.0, false)
	assert_eq(calm.camera(), first)
	assert_eq(calm.layer_offset(0), Vector2.ZERO)
	assert_ne(moving.camera(), TEST_SCENE.panels[0].camera_from)
	assert_ne(moving.layer_offset(0), Vector2.ZERO)


func test_finishing_a_cutscene_beat_advances_the_saga() -> void:
	var data: SagaData = SagaData.new()
	var chapter: SagaChapter = SagaChapter.new()
	chapter.id = &"c1"
	var scene: SagaBeat = SagaBeat.new()
	scene.id = &"intro"
	scene.kind = SagaBeat.Kind.CUTSCENE
	scene.payload = TEST_SCENE
	var after: SagaBeat = SagaBeat.new()
	after.id = &"orders"
	after.kind = SagaBeat.Kind.CUTSCENE
	after.payload = TEST_SCENE
	chapter.aurora.assign([scene, after])
	chapter.eclipse.assign([scene, after])
	data.chapters.assign([chapter])
	var progress: SagaProgress = SagaProgress.new(data, "")
	progress.open_profile(StoryCampaign.create("Iria", 0, 0, 0, 1, 1))
	var router: Calls = Calls.new()
	var mode: SagaMode = SagaMode.new(progress)
	mode.navigate = router.change
	mode.launch()
	assert_eq(router.routes.back(), &"cutscene")
	var completed: Callable = router.params.back()["completed"]
	completed.call()
	assert_eq(progress.beat(), after)
	assert_eq(progress.profile.skill_points, 0, "a scene gives no ground reward")
