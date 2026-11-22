extends TestCase

const MODEL = preload("res://screens/saga/saga_hub_model.gd")


func _progress(chapter: int = 0, beat: int = 0, path: int = 0) -> SagaProgress:
	var progress: SagaProgress = SagaProgress.new(SagaMode.campaign_data(), "")
	progress.open_profile(StoryCampaign.create("Iria", path, 0, 0, 1, 1))
	progress.chapter_index = chapter
	progress.beat_index = beat
	return progress


func test_map_rows_mark_done_current_and_locked_chapters() -> void:
	var model: MODEL = MODEL.new(_progress(4, 2))
	var rows: Array[Dictionary] = model.chapters()
	assert_eq(rows.size(), 9)
	assert_eq(rows[0]["state"], &"done")
	assert_eq(rows[4]["state"], &"current")
	assert_eq(rows[4]["note"], model.tr("SAGA_UI_CHAPTER_CURRENT").format({"index": 3, "total": rows[4]["beats"].size()}))
	assert_eq(rows[5]["state"], &"locked")
	assert_eq(rows[5]["note"], model.tr("SAGA_UI_CHAPTER_LOCKED").format({"number": 5}) + " · " + model.tr("SAGA_UI_MILESTONE"))
	assert_true(rows[2]["milestone"])


func test_every_beat_kind_has_a_name_code_and_win_text() -> void:
	var model: MODEL = MODEL.new(_progress())
	for kind in SagaBeat.Kind.size():
		assert_false(model.kind_name(kind).is_empty())
		assert_false(model.kind_code(kind).is_empty())
		assert_true(model.kind_code(kind).length() <= 2, "the provisional icon fits the chip")


func test_beat_cards_show_mode_win_equipment_and_reward_for_the_next_beat() -> void:
	var model: MODEL = MODEL.new(_progress(4, 4))
	var next: Dictionary = model.beat_card(4)
	assert_eq(next["state"], &"current")
	assert_eq(next["heading"], model.tr("SAGA_UI_NEXT"))
	assert_eq(next["kind"], model.tr("SAGA_UI_KIND_SIDE"))
	assert_eq(next["facts"].size(), 2)
	assert_true(next["facts"][0].contains(model.tr("SAGA_UI_WIN_SIDE")))
	assert_eq(next["reward"], model.tr("SAGA_UI_REWARD_SKILL").format({"points": StoryCampaign.CAMPAIGN.skill_points_win}))
	model.progress.rewarded.append(String(model.progress.chapter().id))
	assert_eq(model.beat_card(4)["reward"], model.tr("SAGA_UI_REWARD_PROGRESS"), "a chapter pays its ground reward once")
	assert_eq(model.beat_card(0)["brief"], model.tr("SAGA_UI_DONE_BEAT"))
	assert_eq(model.beat_card(6)["brief"], model.tr("SAGA_UI_LOCKED_BEAT"))
	assert_true(model.beat_card(99).is_empty())


func test_hunts_name_their_own_condition() -> void:
	var progress: SagaProgress = _progress(6)
	var model: MODEL = MODEL.new(progress)
	for beat in model.current_beats():
		if beat.kind == SagaBeat.Kind.HUNT:
			assert_eq(model.win_condition(beat), model.tr((beat.payload as HuntData).condition.description_key))


func test_choices_show_consequence_or_why_they_are_locked() -> void:
	var progress: SagaProgress = _progress(8)
	var model: MODEL = MODEL.new(progress)
	var fate: SagaBeat = null
	for beat in model.current_beats():
		if beat.kind == SagaBeat.Kind.CHOICE:
			fate = beat
	var lines: Array[Dictionary] = model.options(fate)
	var teams: Dictionary = lines.filter(func(line: Dictionary) -> bool: return line["id"] == &"teams")[0]
	assert_false(teams["available"])
	assert_eq(teams["detail"], model.tr("SAGA_UI_REQUIRES"))
	progress.choices[&"routes"] = &"shared"
	progress.choices[&"civil_line"] = &"joint"
	teams = model.options(fate).filter(func(line: Dictionary) -> bool: return line["id"] == &"teams")[0]
	assert_true(teams["available"])
	assert_false(teams["detail"].is_empty())


func test_epilogue_lists_the_choices_made_and_equipment_has_four_rows() -> void:
	var progress: SagaProgress = _progress()
	var guard: int = 0
	while not progress.has_finished() and guard < 200:
		guard += 1
		var beat: SagaBeat = progress.beat()
		if beat.kind == SagaBeat.Kind.CHOICE:
			progress.advance(beat, (beat.payload as SagaChoice).options[0].id)
		else:
			progress.advance(beat)
	var model: MODEL = MODEL.new(progress)
	assert_eq(model.epilogue().size(), progress.choices.size())
	var rows: Array[Dictionary] = model.equipment_rows(progress.profile)
	assert_eq(rows.size(), 4)
	assert_eq(rows[3]["id"], &"hangar")
