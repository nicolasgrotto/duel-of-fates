extends TestCase

const MODEL = preload("res://screens/side/side_menu_model.gd")
const SAVE_PATH: String = "user://test_side_menu_model.cfg"
const ROOFTOPS: SideLevelData = preload("res://data/side/levels/suspended_rooftops.tres")
const DECK: SideLevelData = preload("res://data/side/levels/skyborne_deck.tres")
const REFINERY: SideLevelData = preload("res://data/side/levels/refinery_conduits.tres")


func _progress() -> SideProgress:
	DirAccess.remove_absolute(SAVE_PATH)
	var progress: SideProgress = SideProgress.new()
	progress.path = SAVE_PATH
	return progress


func _result(level: SideLevelData, ticks: int, taken: Array[int]) -> SideResult:
	var result: SideResult = SideResult.new()
	result.level_id = level.id
	result.won = true
	result.ticks = ticks
	var capsules: PackedByteArray = PackedByteArray()
	capsules.resize(level.sections.size())
	for index in taken:
		capsules[index] = 1
	result.capsule_mask = SideProgress.capsule_mask(level.sections, capsules)
	result.capsule_full = SideProgress.capsule_mask(level.sections)
	result.collected = result.capsule_mask == result.capsule_full
	return result


func test_rows_show_new_and_cleared_levels_with_capsules_and_best_time() -> void:
	var model: MODEL = MODEL.new(_progress())
	var fresh: Dictionary = model.row(REFINERY)
	assert_eq(fresh.state, StatusGlyph.State.AVAILABLE)
	assert_eq(fresh.mark, "0/5")
	assert_eq(fresh.time, model.tr("SIDE_MENU_NEW"))
	assert_eq(model.progress.record(_result(REFINERY, 6000, [0, 2])), OK)
	var cleared: Dictionary = model.row(REFINERY)
	assert_eq(cleared.state, StatusGlyph.State.COMPLETED)
	assert_eq(cleared.mark, "2/5")
	assert_eq(cleared.time, "100.00 s")
	DirAccess.remove_absolute(SAVE_PATH)


func test_capsules_add_up_across_attempts_and_unlock_the_tint() -> void:
	var progress: SideProgress = _progress()
	progress.record(_result(REFINERY, 7000, [0, 1, 2]))
	assert_false(progress.has_color(REFINERY.id))
	progress.record(_result(REFINERY, 6500, [3, 4]))
	assert_true(progress.has_color(REFINERY.id), "every capsule across two attempts")
	assert_eq(MODEL.new(progress).capsules_taken(REFINERY), 5)
	DirAccess.remove_absolute(SAVE_PATH)


func test_old_saves_without_capsules_still_load() -> void:
	var progress: SideProgress = _progress()
	var data: ConfigFile = ConfigFile.new()
	data.set_value(String(REFINERY.id), "ticks", 4000)
	data.set_value(String(REFINERY.id), "collected", true)
	data.save(SAVE_PATH)
	var model: MODEL = MODEL.new(progress)
	assert_eq(model.capsules_taken(REFINERY), 0)
	assert_true(progress.has_color(REFINERY.id))
	assert_eq(model.row(REFINERY).state, StatusGlyph.State.COMPLETED)
	DirAccess.remove_absolute(SAVE_PATH)


func test_every_menu_level_lists_one_objective_per_section_and_its_boss() -> void:
	var model: MODEL = MODEL.new(_progress())
	for level in SideMode.LEVELS:
		var lines: PackedStringArray = model.objectives(level)
		assert_eq(lines.size(), level.sections.size(), String(level.id))
		for line in lines:
			assert_false(line.is_empty())
		assert_true(MODEL.enemy_tactics(level).size() >= 3, String(level.id))
		assert_false(MODEL.enemy_tactics(level).has(SideEnemyData.Tactic.BOSS))
	assert_eq(MODEL.boss_of(ROOFTOPS).character.id, &"heron")
	assert_eq(MODEL.boss_of(DECK).character.id, &"lynx")
	assert_eq(MODEL.boss_of(REFINERY), null)
	assert_eq(model.objectives(DECK)[3], model.tr("SIDE_DECK_LOCKS"))
	assert_eq(model.objectives(REFINERY)[4], model.tr("SIDE_REFINERY_GATE"))
	var tutorial: PackedStringArray = model.objectives(SideMode.TUTORIAL)
	assert_false(tutorial.is_empty())


func test_enemy_plates_skip_the_boss_slot() -> void:
	assert_eq(MODEL.plate_index(SideEnemyData.Tactic.HEAVY), 4)
	assert_eq(MODEL.plate_index(SideEnemyData.Tactic.SNIPER), 5)
	assert_eq(MODEL.plate_index(SideEnemyData.Tactic.ADEPT), 8)
	for tactic in SideEnemyData.Tactic.size():
		if tactic != SideEnemyData.Tactic.BOSS:
			assert_false(MODEL.ENEMY_KEYS[tactic].is_empty())


func test_result_lines_compare_with_the_best_time_and_name_the_failure() -> void:
	var model: MODEL = MODEL.new(_progress())
	var result: SideResult = _result(DECK, 6000, [])
	assert_eq(model.record_line(result), model.tr("SIDE_MENU_FIRST_TIME"))
	result.previous_best = 7000
	assert_eq(model.record_line(result), model.tr("SIDE_MENU_RECORD").format({"time": "116.67"}))
	result.previous_best = 5000
	assert_eq(model.record_line(result), model.tr("SIDE_BEST").format({"time": "83.33"}))
	result.resumed = true
	assert_eq(model.record_line(result), model.tr("SIDE_MENU_RESUMED"))
	result.won = false
	result.objective_failed = true
	assert_eq(model.record_line(result), model.tr("SIDE_MENU_FAIL_ESCAPE"))
	result.objective_failed = false
	assert_eq(model.record_line(result), model.tr("SIDE_MENU_FAIL_DOWN"))
	result.sections_done = PackedByteArray([1, 1, 0, 0, 0])
	var lines: Array[Dictionary] = model.result_objectives(DECK, result)
	assert_eq(lines.size(), 5)
	assert_true(lines[1].done)
	assert_false(lines[2].done)


func test_mode_fills_the_result_with_capsules_sections_and_previous_best() -> void:
	var mode: SideMode = SideMode.new(DECK, preload("res://data/characters/guardian/guardian.tres"), SideLoadout.new())
	mode.progress = _progress()
	var attempt: SideSimulation = mode.create_simulation()
	attempt.capsules[0] = 1
	attempt.capsules[2] = 1
	attempt.section_done.fill(1)
	attempt.completed = true
	attempt.won = true
	mode.finish(attempt)
	assert_eq(mode.result.capsule_mask, 0b101)
	assert_eq(mode.result.capsule_full, 0b1111)
	assert_eq(mode.result.sections_done.size(), 5)
	assert_eq(mode.result.previous_best, 0)
	assert_eq(MODEL.new(mode.progress).capsules_taken(DECK), 2)
	DirAccess.remove_absolute(SAVE_PATH)
