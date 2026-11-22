extends TestCase

const SAVE_PATH: String = "user://test_saga_campaign.cfg"
const TOTALS: Array[int] = [42, 36, 30]
const WAY_OUT_KINDS: Array[SagaBeat.Kind] = [
	SagaBeat.Kind.DIALOGUE, SagaBeat.Kind.INFILTRATION, SagaBeat.Kind.INCURSION, SagaBeat.Kind.SPACE,
	SagaBeat.Kind.SIDE, SagaBeat.Kind.DUEL, SagaBeat.Kind.HUNT, SagaBeat.Kind.CHOICE,
]


func _data() -> SagaData:
	return SagaMode.campaign_data()


func _progress(path: int, difficulty: int = 1) -> SagaProgress:
	var progress: SagaProgress = SagaProgress.new(_data(), "")
	progress.open_profile(StoryCampaign.create("Iria", path, 0, 0, 1, difficulty))
	return progress


func _play_through(progress: SagaProgress, picks: Dictionary) -> void:
	var guard: int = 0
	while not progress.has_finished() and guard < 200:
		guard += 1
		var beat: SagaBeat = progress.beat()
		if beat.kind == SagaBeat.Kind.CHOICE:
			assert_eq(progress.advance(beat, picks.get(beat.id, (beat.payload as SagaChoice).options[0].id)), OK, String(beat.id))
		else:
			assert_eq(progress.advance(beat), OK, String(beat.id))


func test_nine_chapters_in_order_with_milestones_and_point_table() -> void:
	var data: SagaData = _data()
	assert_eq(data.chapters.size(), 9)
	for index in data.chapters.size():
		var chapter: SagaChapter = data.chapters[index]
		assert_eq(chapter.number, index + 1)
		assert_eq(chapter.milestone, chapter.number in [3, 6], "chapter %d" % chapter.number)
		assert_eq(chapter.aurora.size(), chapter.eclipse.size(), "mirrored beats in chapter %d" % chapter.number)
		for beat_index in chapter.aurora.size():
			assert_eq(chapter.aurora[beat_index].kind, chapter.eclipse[beat_index].kind)
	assert_eq(data.chapters[4].id, &"the_way_out")
	for difficulty in 3:
		var total: int = 21
		for chapter in data.chapters:
			total += chapter.attribute_points[difficulty]
		assert_eq(total, TOTALS[difficulty], "difficulty %d" % difficulty)


func test_chapter_five_keeps_its_beats() -> void:
	var chapter: SagaChapter = _data().chapters[4]
	for path in 2:
		var beats: Array[SagaBeat] = chapter.beats(path)
		assert_eq(beats.size(), WAY_OUT_KINDS.size())
		for index in beats.size():
			assert_eq(beats[index].kind, WAY_OUT_KINDS[index])
	assert_eq((chapter.aurora[1].payload as Resource).resource_path, "res://data/infiltration/missions/first_access.tres")
	assert_eq((chapter.aurora[4].payload as Resource).resource_path, "res://data/side/levels/refinery_conduits.tres")


func test_both_paths_reach_their_endings_with_points_and_milestones() -> void:
	for path in 2:
		var progress: SagaProgress = _progress(path)
		_play_through(progress, {&"routes": &"shared", &"names": &"public", &"civil_line": &"joint", &"fate": &"teams"})
		assert_true(progress.has_finished())
		assert_eq(progress.profile.skill_points, 29, "nine first ground victories and two milestones")
		assert_eq(progress.profile.slots_open, 3)
		assert_true(progress.flags().has("c9_fate=teams"))


func test_four_endings_follow_path_and_fate() -> void:
	var endings: SagaEndingSet = load("res://data/saga/endings.tres")
	var expected: Dictionary = {[0, "faction"]: &"ring_guard", [0, "teams"]: &"ring_open", [1, "faction"]: &"eclipse_seal", [1, "teams"]: &"free_glade"}
	for key in expected:
		var flags: Dictionary = {"c9_fate=%s" % key[1]: true, "c5_names=public": true}
		var ending: SagaEnding = endings.pick(key[0], flags)
		assert_eq(ending.id, expected[key])
		var public: EndingData = ending.to_ending(flags)
		var private: EndingData = ending.to_ending({"c9_fate=%s" % key[1]: true, "c5_names=private": true})
		assert_eq(public.lines.size(), private.lines.size(), "one witness line either way")
		assert_ne(public.lines, private.lines)


func test_teams_option_needs_shared_routes_and_joint_watch() -> void:
	var fate: SagaChoice = null
	for beat in _data().chapters[8].aurora:
		if beat.kind == SagaBeat.Kind.CHOICE:
			fate = beat.payload
	var teams: SagaOption = fate.find(&"teams")
	var progress: SagaProgress = _progress(0)
	assert_false(progress.option_available(teams))
	progress.choices[&"routes"] = &"shared"
	assert_false(progress.option_available(teams))
	progress.choices[&"civil_line"] = &"joint"
	assert_true(progress.option_available(teams))
	progress.choices[&"routes"] = &"sealed"
	assert_false(progress.option_available(teams))
	assert_true(progress.option_available(fate.find(&"faction")))


func test_dialogue_lines_follow_the_flags() -> void:
	var progress: SagaProgress = _progress(0)
	var mode: SagaMode = SagaMode.new(progress)
	var encounter: EncounterData = _data().chapters[4].aurora[0].payload
	progress.choices[&"routes"] = &"shared"
	var shared: EncounterData = mode.filtered(encounter)
	assert_eq(shared.before.size(), encounter.before.size() - 1)
	assert_eq(shared.before.back().text_key, "SAGA_C5_DIALOGUE_A1")
	progress.choices[&"routes"] = &"sealed"
	assert_eq(mode.filtered(encounter).before.back().text_key, "SAGA_C5_DIALOGUE_A2")
	assert_eq(encounter.before.size(), 5, "the source encounter keeps every line")


func test_defeat_keeps_confirmed_rewards_and_resume_works_mid_chapter() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	var progress: SagaProgress = SagaProgress.new(_data(), SAVE_PATH)
	progress.open_profile(StoryCampaign.create("Iria", 1, 0, 0, 1, 1))
	for step in 3:
		progress.advance(progress.beat())
	var points: int = progress.profile.skill_points
	var pending: SagaBeat = progress.beat()
	var loaded: SagaProgress = SagaProgress.new(_data(), SAVE_PATH)
	loaded.read()
	assert_eq(loaded.beat().id, pending.id)
	assert_eq(loaded.chapter().id, progress.chapter().id)
	assert_eq(loaded.profile.skill_points, points, "the failed attempt does not take rewards away")
	DirAccess.remove_absolute(SAVE_PATH)


func test_old_saves_without_version_load() -> void:
	var progress: SagaProgress = _progress(0)
	for step in 5:
		progress.advance(progress.beat())
	var snapshot: Dictionary = progress.capture()
	assert_eq(snapshot["version"], SagaProgress.VERSION)
	snapshot.erase("version")
	var old: SagaProgress = SagaProgress.new(_data(), "")
	old.restore(snapshot)
	assert_eq(old.beat().id, progress.beat().id)
	assert_eq(old.chapter_index, progress.chapter_index)


func test_map_marks_done_current_and_locked_beats() -> void:
	var progress: SagaProgress = _progress(0)
	progress.advance(progress.beat())
	var chapters: Array[Dictionary] = progress.map()
	assert_eq(chapters.size(), 9)
	assert_eq(chapters[0]["beats"][0]["state"], &"done")
	assert_eq(chapters[0]["beats"][1]["state"], &"current")
	assert_eq(chapters[1]["beats"][0]["state"], &"locked")


func test_new_saga_asks_before_replacing_progress() -> void:
	var progress: SagaProgress = _progress(0)
	var mode: SagaMode = SagaMode.new(progress)
	var routes: Array[StringName] = []
	mode.navigate = func(screen: StringName, _params: Dictionary = {}) -> void: routes.append(screen)
	assert_false(mode.begin_profile(), "an unfinished Saga is not replaced silently")
	assert_true(routes.is_empty())
	assert_true(mode.begin_profile(true))
	assert_eq(routes.back(), &"story_new")


func test_story_save_is_untouched_by_a_full_saga() -> void:
	var before: String = FileAccess.get_sha256(SaveService.path) if FileAccess.file_exists(SaveService.path) else ""
	var progress: SagaProgress = SagaProgress.new(_data(), SAVE_PATH)
	progress.open_profile(StoryCampaign.create("Iria", 0, 0, 0, 1, 1))
	_play_through(progress, {})
	var after: String = FileAccess.get_sha256(SaveService.path) if FileAccess.file_exists(SaveService.path) else ""
	assert_eq(after, before)
	DirAccess.remove_absolute(SAVE_PATH)
