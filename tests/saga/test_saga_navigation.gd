extends TestCase

const SAGA_PATH: String = "user://test_saga_navigation.cfg"
const WAY_OUT: int = 4
const STORY_PATH: String = "user://test_saga_navigation_progress.cfg"
const SPACE_MENU: GDScript = preload("res://screens/space/space_menu.gd")
const EDITORS: Array[StringName] = [&"story_attributes", &"story_powers", &"story_arsenal"]


class Router:
	var screen: StringName
	var params: Dictionary = {}

	func change(to: StringName, values: Dictionary = {}) -> void:
		screen = to
		params = values


class Holder:
	func ping() -> void:
		pass


var _story_path: String
var _router_busy: bool


func before_each() -> void:
	_story_path = SaveService.path
	_router_busy = SceneRouter._busy
	SceneRouter._busy = true
	SagaMode.release()
	for path in [SAGA_PATH, STORY_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	SaveService.path = STORY_PATH
	SaveService.reset()
	SaveService.campaign = StoryCampaign.create("Classic", 1, 2, 0, 0, 1).to_dict()
	SaveService.save_progress()


func _restore() -> void:
	SagaMode.release()
	for path in [SAGA_PATH, STORY_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	SaveService.path = _story_path
	SaveService.load_progress()
	SceneRouter._busy = _router_busy


static func _hash(path: String) -> String:
	return FileAccess.get_sha256(path)


func _session() -> SagaMode:
	return SagaMode.session


func _assert_hub(router: Router, page: SagaMode.Page, label: String) -> void:
	assert_eq(router.screen, &"saga_hub", label)
	assert_eq(router.params.get("page"), page, label)
	assert_true(router.params.get("mode") == _session(), label)


func _start(router: Router) -> WeakRef:
	var mode: SagaMode = SagaMode.new(SagaProgress.new(SagaMode.campaign_data(), SAGA_PATH))
	mode.navigate = router.change
	var probe: WeakRef = weakref(mode)
	mode.open()
	return probe


func _create_profile(router: Router, path: int) -> StoryCampaign:
	(router.params["mode"] as SagaMode).begin_profile()
	assert_eq(router.screen, &"story_new")
	var created: Callable = router.params["created"]
	assert_true(created.is_valid(), "the creation screen can still report to the Saga")
	assert_true((router.params["back"] as Callable).is_valid())
	var profile: StoryCampaign = StoryCampaign.create("Iria", path, path, 0, 1, 1)
	var credits: int = profile.credits
	created.call(profile)
	assert_eq(router.screen, &"story_attributes")
	var saved: SagaProgress = SagaProgress.new(SagaMode.campaign_data(), SAGA_PATH)
	saved.read()
	assert_eq(saved.error, OK)
	assert_eq(saved.profile.name, "Iria")
	assert_eq(saved.profile.credits, credits + 150, "opening credits land in the Saga save")
	return profile


func _visit_editors(router: Router) -> void:
	for screen in EDITORS:
		if router.screen != screen:
			_session().edit(screen)
		var editor: StoryEditorContext = StoryEditorContext.new(router.params)
		assert_false(editor.orphaned, String(screen))
		assert_true(editor.campaign == _session().progress.profile, String(screen))
		editor.campaign.credits += 1
		editor.save()
		var saved: SagaProgress = SagaProgress.new(SagaMode.campaign_data(), SAGA_PATH)
		saved.read()
		assert_eq(saved.profile.credits, editor.campaign.credits, "%s saves into the Saga" % screen)
		editor.leave()
		_assert_hub(router, SagaMode.Page.EQUIPMENT, String(screen))
	_session().hangar()
	assert_eq(router.screen, &"space_ships")
	assert_true(router.params["progress"] == _session().progress.space)
	(router.params["persist"] as Callable).call()
	(router.params["back"] as Callable).call()
	_assert_hub(router, SagaMode.Page.EQUIPMENT, "hangar")


func _report(router: Router, beat: SagaBeat) -> void:
	var running: RefCounted = _session().running
	match beat.kind:
		SagaBeat.Kind.DIALOGUE:
			assert_eq(router.screen, &"dialogue")
			(router.params["completed"] as Callable).call()
		SagaBeat.Kind.INCURSION:
			var won: BlasterOpsMissionResult = BlasterOpsMissionResult.new()
			won.won = true
			(running as BlasterOpsMode).finished.emit(won)
		SagaBeat.Kind.INFILTRATION:
			(running as InfiltrationMode).infiltration_finished.emit(true)
		SagaBeat.Kind.SPACE:
			var flight: SpaceMissionResult = SpaceMissionResult.new()
			flight.mission_id = (beat.payload as SpaceMissionData).id
			flight.outcome = SpaceMissionState.Outcome.COMPLETED
			flight.ticks = 600
			flight.rating = 1
			(running as SpaceMode).finished.emit(flight)
		SagaBeat.Kind.SIDE:
			assert_eq(router.screen, &"side_screen")
			var side: SideResult = SideResult.new()
			side.won = true
			(router.params["mode"] as SideMode).finished.emit(side)
		SagaBeat.Kind.DUEL, SagaBeat.Kind.HUNT:
			(running as SagaDuel).finished.emit(true)


func _play_chapter(router: Router, path: int) -> void:
	var progress: SagaProgress = _session().progress
	var beats: Array[SagaBeat] = progress.chapter().beats(path)
	for index in beats.size():
		var beat: SagaBeat = beats[index]
		var label: String = "path %d beat %d" % [path, index]
		assert_true(progress.beat() == beat, label)
		if beat.kind == SagaBeat.Kind.CHOICE:
			_session().choose((beat.payload as SagaChoice).options[0].id)
		else:
			_session().launch()
			if router.screen == &"saga_hub":
				router.params = {}
			_report(router, beat)
		assert_eq(router.screen, &"saga_hub", label)
		assert_true(_session().progress.beat() != beat, "%s moved on" % label)
		if router.params.get("page") == SagaMode.Page.RESULT:
			assert_true(_session().won, label)


func test_the_saga_owns_its_flow_through_every_screen_on_both_paths() -> void:
	var story_hash: String = _hash(STORY_PATH)
	var classic: Dictionary = SaveService.campaign.duplicate(true)
	for path in 2:
		if FileAccess.file_exists(SAGA_PATH):
			DirAccess.remove_absolute(SAGA_PATH)
		var router: Router = Router.new()
		var probe: WeakRef = _start(router)
		assert_true(probe.get_ref() != null, "the Saga lives after the menu lets go of it")
		_assert_hub(router, SagaMode.Page.HUB, "open")
		_create_profile(router, path)
		_session().progress.chapter_index = WAY_OUT
		_session().progress.beat_index = 0
		_session().progress.save()
		assert_true(probe.get_ref() != null, "the Saga lives while only callables point to it")
		_visit_editors(router)
		_play_chapter(router, path)
		assert_eq(_session().progress.chapter().id, &"c6", "the Way Out leads to chapter 6")
		_session().exit()
		assert_eq(router.screen, &"menu")
		assert_eq(SagaMode.session, null)
		assert_eq(probe.get_ref(), null, "leaving the Saga frees it")
	assert_eq(_hash(STORY_PATH), story_hash, "the Story save is untouched")
	assert_eq(SaveService.campaign, classic)
	_restore()


func test_reused_story_screens_never_save_the_story_when_their_flow_is_gone() -> void:
	var story_hash: String = _hash(STORY_PATH)
	var classic: Dictionary = SaveService.campaign.duplicate(true)
	var holder: Holder = Holder.new()
	var dead: Callable = holder.ping
	holder = null
	assert_false(dead.is_valid())
	assert_false(StoryEditorContext.broken_link({}, "persist"), "absent means the Story flow")
	assert_true(StoryEditorContext.broken_link({"persist": dead}, "persist"))
	assert_true(StoryEditorContext.broken_link({"persist": 3}, "persist"))
	assert_false(StoryEditorContext.broken_link({"persist": _restore}, "persist"))
	var profile: StoryCampaign = StoryCampaign.create("Lost", 0, 0, 0, 0, 1)
	for params in [{"profile": profile, "persist": dead, "back": dead}, {"profile": profile, "persist": _restore, "back": dead}, {"profile": null, "persist": _restore, "back": _restore}]:
		var editor: StoryEditorContext = StoryEditorContext.new(params)
		assert_true(editor.orphaned)
		if editor.campaign != null:
			editor.campaign.credits += 50
		editor.save()
	var story_flow: StoryEditorContext = StoryEditorContext.new({})
	assert_false(story_flow.orphaned, "the Story hub still opens the editors without params")
	assert_eq(story_flow.campaign.name, "Classic")
	assert_true(SPACE_MENU._lost_flow({"persist": dead}))
	assert_true(SPACE_MENU._lost_flow({"progress": null}))
	assert_false(SPACE_MENU._lost_flow({}))
	assert_eq(_hash(STORY_PATH), story_hash)
	assert_eq(SaveService.campaign, classic)
	_restore()


func test_a_new_story_campaign_keeps_the_one_it_replaces() -> void:
	var first: Dictionary = SaveService.campaign.duplicate(true)
	var replacement: StoryCampaign = StoryCampaign.create("Second", 0, 0, 0, 0, 1)
	replacement.save_as_new()
	assert_eq(SaveService.campaign_previous, first)
	SaveService.load_progress()
	assert_eq(SaveService.campaign_previous, first, "the copy survives a reload")
	assert_eq(SaveService.campaign["name"], "Second")
	SaveService.reset()
	SaveService.save_progress()
	StoryCampaign.create("Only", 0, 0, 0, 0, 1).save_as_new()
	var file: ConfigFile = ConfigFile.new()
	assert_eq(file.load(STORY_PATH), OK)
	assert_false(file.has_section_key(SaveService.SECTION, "campaign_previous"), "nothing to keep, nothing written")
	_restore()


func test_saga_tutorial_walks_hub_beat_result_and_next_without_saving() -> void:
	var story_hash: String = _hash(STORY_PATH)
	var router: Router = Router.new()
	_start(router)
	var mode: SagaMode = _session()
	mode.start_practice()
	_assert_hub(router, SagaMode.Page.PRACTICE, "the tutorial opens on its own hub")
	assert_eq(mode.practice.step, SagaPractice.Step.HUB)
	mode.practice_action(&"practice_see")
	assert_eq(mode.practice.step, SagaPractice.Step.BRIEFING)
	mode.practice_action(&"practice_equip")
	assert_eq(router.screen, &"story_arsenal")
	var editor: StoryEditorContext = StoryEditorContext.new(router.params)
	assert_false(editor.orphaned)
	assert_true(editor.campaign == mode.practice.profile)
	editor.save()
	editor.leave()
	_assert_hub(router, SagaMode.Page.PRACTICE, "back from the optional equipment")
	assert_eq(mode.practice.step, SagaPractice.Step.BRIEFING)
	mode.practice_action(&"practice_start")
	assert_eq(mode.practice.step, SagaPractice.Step.FIGHT)
	mode._practice_finished(false)
	_assert_hub(router, SagaMode.Page.PRACTICE, "a lost attempt shows the result")
	assert_eq(mode.practice.step, SagaPractice.Step.RESULT)
	mode.practice_action(&"practice_start")
	mode._practice_finished(true)
	mode.practice_action(&"practice_next")
	assert_eq(mode.practice.step, SagaPractice.Step.DONE)
	mode.practice_action(&"practice_done")
	_assert_hub(router, SagaMode.Page.HUB, "the tutorial ends on the real hub")
	assert_false(FileAccess.file_exists(SAGA_PATH), "the tutorial writes no Saga save")
	assert_eq(_hash(STORY_PATH), story_hash)
	_restore()


func test_new_saga_title_and_equipment_page() -> void:
	var router: Router = Router.new()
	_start(router)
	_session().begin_profile()
	assert_eq(router.params.get("title_key"), "SAGA_UI_NEW_TITLE")
	(router.params["back"] as Callable).call()
	_session().equipment()
	_assert_hub(router, SagaMode.Page.HUB, "no profile, no equipment page")
	_create_profile(router, 0)
	_session().equipment()
	_assert_hub(router, SagaMode.Page.EQUIPMENT, "equipment has its own page")
	_restore()
