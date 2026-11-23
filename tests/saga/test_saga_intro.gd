extends TestCase

const SAGA_PATH: String = "user://test_saga_intro.cfg"
const PATHS: Array[String] = ["aurora", "eclipse"]
const LAYER_SIZE: Vector2i = Vector2i(704, 396)
const MARGIN: Vector2 = Vector2(32.0, 18.0)
const INTRO_SECONDS: float = 31.0


class Router:
	var screen: StringName
	var params: Dictionary = {}

	func change(to: StringName, values: Dictionary = {}) -> void:
		screen = to
		params = values


var _router_busy: bool


func before_each() -> void:
	_router_busy = SceneRouter._busy
	SceneRouter._busy = true
	SagaMode.release()
	if FileAccess.file_exists(SAGA_PATH):
		DirAccess.remove_absolute(SAGA_PATH)


func after_each() -> void:
	SagaMode.release()
	if FileAccess.file_exists(SAGA_PATH):
		DirAccess.remove_absolute(SAGA_PATH)
	SceneRouter._busy = _router_busy


func test_each_path_opens_chapter_one_with_its_intro_scene() -> void:
	var data: SagaData = SagaMode.campaign_data()
	for path in 2:
		var intro: SagaBeat = data.chapters[0].beats(path)[0]
		assert_eq(intro.kind, SagaBeat.Kind.CUTSCENE)
		var scene: CutsceneData = intro.payload as CutsceneData
		assert_true(scene != null, "path %d" % path)
		assert_eq(scene.id, StringName("intro_" + PATHS[path]))
		assert_eq(scene.path, path)
		assert_eq(scene.panels.size(), 6)
		var total: float = 0.0
		for index in scene.panels.size():
			var panel: CutscenePanel = scene.panels[index]
			var label: String = "%s %d" % [PATHS[path], index + 1]
			total += panel.seconds
			assert_eq(panel.layers.size(), 3, label)
			for layer in panel.layers:
				assert_eq(Vector2i(layer.get_width(), layer.get_height()), LAYER_SIZE, label)
			for point in [panel.camera_from, panel.camera_to]:
				assert_true(absf(point.x) <= MARGIN.x and absf(point.y) <= MARGIN.y, "%s camera %s inside the margin" % [label, point])
			assert_ne(tr(panel.caption_key), panel.caption_key, "%s caption translated" % label)
			assert_eq(panel.title, index == scene.panels.size() - 1, "%s: only the closing board is a title card" % label)
		assert_almost(total, INTRO_SECONDS, 0.01)


func test_new_saga_runs_creation_attributes_intro_and_chapter_one() -> void:
	for path in 2:
		SagaMode.release()
		if FileAccess.file_exists(SAGA_PATH):
			DirAccess.remove_absolute(SAGA_PATH)
		var router: Router = Router.new()
		var mode: SagaMode = SagaMode.new(SagaProgress.new(SagaMode.campaign_data(), SAGA_PATH))
		mode.navigate = router.change
		mode.open()
		mode.begin_profile()
		assert_eq(router.screen, &"story_new")
		(router.params["created"] as Callable).call(StoryCampaign.create("Iria", path, 0, 0, 1, 1))
		assert_eq(router.screen, &"story_attributes")
		(router.params["back"] as Callable).call()
		assert_eq(router.screen, &"cutscene", "path %d plays its intro after the attributes" % path)
		assert_eq((router.params["data"] as CutsceneData).id, StringName("intro_" + PATHS[path]))
		var completed: Callable = router.params["completed"]
		completed.call()
		completed.call()
		assert_eq(mode.progress.chapter_index, 0)
		assert_eq(mode.progress.beat_index, 1, "skipping or finishing advances once")
		assert_eq(router.screen, &"saga_hub")
		assert_eq(router.params.get("page"), SagaMode.Page.BRIEFING, "chapter 1 continues with its first conversation")
		SagaMode.release()


func test_leaving_the_attributes_later_goes_back_to_the_equipment_page() -> void:
	var router: Router = Router.new()
	var mode: SagaMode = SagaMode.new(SagaProgress.new(SagaMode.campaign_data(), SAGA_PATH))
	mode.navigate = router.change
	mode.open()
	mode.begin_profile()
	(router.params["created"] as Callable).call(StoryCampaign.create("Iria", 0, 0, 0, 1, 1))
	mode.progress.beat_index = 1
	(router.params["back"] as Callable).call()
	assert_eq(router.screen, &"saga_hub")
	assert_eq(router.params.get("page"), SagaMode.Page.EQUIPMENT)
