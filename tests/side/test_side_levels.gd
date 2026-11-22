extends TestCase

const RUNNER = preload("res://tests/side/side_level_runner.gd")
const REFINERY: SideLevelData = preload("res://data/side/levels/refinery_conduits.tres")
const CROSSFIRE: SideLevelData = preload("res://data/side/levels/crossfire_mine.tres")
const ROOFTOPS: SideLevelData = preload("res://data/side/levels/suspended_rooftops.tres")
const FORGE: SideLevelData = preload("res://data/side/levels/forge_passage.tres")
const DECK: SideLevelData = preload("res://data/side/levels/skyborne_deck.tres")
const NORMAL: AiDifficultyData = preload("res://data/balance/ai/difficulty_normal.tres")
const STYLE_BODIES: Array[String] = ["guardian", "shadow", "heron", "holster", "wasp", "bastion"]
const WALL_BODIES: Array[String] = ["heron", "guardian"]

const HERON: CharacterData = preload("res://data/characters/heron/heron.tres")
const GUARDIAN: CharacterData = preload("res://data/characters/guardian/guardian.tres")
const SAVE_TEST_PATH: String = "user://side_progress_test.cfg"


func test_level_data_has_distinct_arenas_enemies_and_hidden_rewards() -> void:
	var arenas: Array[StringName] = []
	var tactics: PackedInt32Array = []
	var listed: Array = load("res://data/side/side_levels.tres").get("levels")
	assert_false(listed.is_empty())
	assert_eq(SideMode.LEVELS.size(), listed.size())
	for index in listed.size():
		assert_true(SideMode.LEVELS[index] == listed[index], "the menu order comes from data")
	for level in SideMode.LEVELS:
		assert_false(level.arena.id in arenas)
		arenas.append(level.arena.id)
		assert_true(level.loot_color.a > 0.0)
		assert_true(level.world_bounds.has_point(level.loot_position))
		assert_false(level.exit_area.has_point(level.loot_position))
		assert_true(level.checkpoints.size() > 0)
		for enemy in level.enemies:
			if not tactics.has(enemy.tactic):
				tactics.append(enemy.tactic)
			assert_true(enemy.character != null)
			assert_true(enemy.armored or enemy.tactic == SideEnemyData.Tactic.BOSS)
	for tactic in SideEnemyData.Tactic.BOSS + 1:
		assert_true(tactics.has(tactic), "original profile %d still appears" % tactic)


func test_all_four_levels_can_be_cleared_by_intents() -> void:
	for stage in SideMode.LEVELS:
		var run: Dictionary = RUNNER.clear(SideMode.new(stage, HERON, SideLoadout.new(), true))
		var attempt: SideSimulation = run["sim"]
		assert_true(run["won"], "%s x=%.1f y=%.1f hp=%.1f foes=%d falls=%d" % [stage.id, attempt.player.x, attempt.player.y, attempt.player.health, attempt.living_enemies(), attempt.pit_falls])


func test_long_levels_are_cleared_by_every_story_style_and_without_wall_jump() -> void:
	for stage in [REFINERY, CROSSFIRE]:
		var ids: Array[String] = STYLE_BODIES if stage == REFINERY else WALL_BODIES
		for id in ids:
			var character: CharacterData = load("res://data/characters/%s/%s.tres" % [id, id])
			var run: Dictionary = RUNNER.clear(SideMode.new(stage, character, SideLoadout.new(), true))
			var attempt: SideSimulation = run["sim"]
			print("side pilot %s %s ticks=%d retries=%d sections=%d/%d" % [stage.id, id, run["ticks"], run["retries"], attempt.objectives_done(), attempt.sections.size()])
			assert_true(run["won"], "%s %s x=%.1f section=%d" % [stage.id, id, attempt.player.x, attempt.section])
			assert_eq(attempt.sections.size(), 5)


func test_rooftops_and_forge_are_cleared_against_the_duel_ai_boss() -> void:
	for stage in [ROOFTOPS, FORGE]:
		var ids: Array[String] = STYLE_BODIES if stage == ROOFTOPS else WALL_BODIES
		for id in ids:
			var character: CharacterData = load("res://data/characters/%s/%s.tres" % [id, id])
			var run: Dictionary = RUNNER.clear(SideMode.new(stage, character, SideLoadout.new(), true), true, NORMAL)
			var attempt: SideSimulation = run["sim"]
			print("side pilot %s %s ticks=%d retries=%d sections=%d/%d" % [stage.id, id, run["ticks"], run["retries"], attempt.objectives_done(), attempt.sections.size()])
			assert_true(run["won"], "%s %s x=%.1f section=%d" % [stage.id, id, attempt.player.x, attempt.section])
			assert_eq(attempt.sections.size(), 4 if stage == ROOFTOPS else 5)


func test_deck_is_cleared_by_every_story_style_against_the_duel_ai_boss() -> void:
	assert_eq(SideMode.LEVELS.find(DECK), 4, "the Deck comes after the Forge")
	for id in STYLE_BODIES:
		var character: CharacterData = load("res://data/characters/%s/%s.tres" % [id, id])
		var run: Dictionary = RUNNER.clear(SideMode.new(DECK, character, SideLoadout.new(), true), true, NORMAL)
		var attempt: SideSimulation = run["sim"]
		print("side pilot %s %s ticks=%d retries=%d sections=%d/%d" % [DECK.id, id, run["ticks"], run["retries"], attempt.objectives_done(), attempt.sections.size()])
		assert_true(run["won"], "%s %s x=%.1f section=%d" % [DECK.id, id, attempt.player.x, attempt.section])


func test_deck_gate_opens_one_segment_per_lock() -> void:
	var attempt: SideSimulation = SideMode.new(DECK, GUARDIAN, SideLoadout.new(), true).create_simulation()
	var doors: Array[int] = []
	for index in DECK.devices.size():
		if DECK.devices[index].kind == SideSimulation.SideDeviceData.Kind.DOOR:
			doors.append(index)
	assert_eq(doors.size(), 3)
	var opened: int = 0
	for index in DECK.devices.size():
		if DECK.devices[index].kind != SideSimulation.SideDeviceData.Kind.TERMINAL:
			continue
		attempt._switch_device(index)
		opened += 1
		var open_doors: int = 0
		for door in doors:
			open_doors += attempt.device_on[door]
		assert_eq(open_doors, opened)


func test_old_side_save_loads_without_the_deck() -> void:
	var progress: SideProgress = SideProgress.new()
	progress.path = SAVE_TEST_PATH
	DirAccess.remove_absolute(SAVE_TEST_PATH)
	var result: SideResult = SideResult.new()
	result.level_id = &"side_refinery"
	result.won = true
	result.ticks = 4000
	assert_eq(progress.record(result), OK)
	var reloaded: SideProgress = SideProgress.new()
	reloaded.path = SAVE_TEST_PATH
	assert_eq(reloaded.best_time(&"side_refinery"), 4000)
	assert_eq(reloaded.best_time(DECK.id), 0)
	assert_false(reloaded.has_color(DECK.id))
	DirAccess.remove_absolute(SAVE_TEST_PATH)


func test_each_enemy_starts_a_move_before_it_can_connect() -> void:
	for stage in SideMode.LEVELS:
		var attempt: SideSimulation = SideMode.new(stage, GUARDIAN, SideLoadout.new(), true).create_simulation()
		for slot in range(1, attempt.actor_count):
			var data: SideEnemyData = attempt.occupant(slot)
			if data == null or data.tactic == SideEnemyData.Tactic.BOSS or not attempt.combatant_active(slot):
				continue
			var index: int = slot - 1
			var fighter: FighterState = attempt.fighters[slot]
			var controller: SideEnemyController = SideEnemyController.new(data)
			var intent: Intent = Intent.new()
			attempt.player.x = fighter.x - data.attack_range * 0.6
			attempt.player.y = fighter.y
			controller.produce(attempt, index + 1, intent)
			assert_true(intent.pressed != 0, str(data.tactic))
			attempt.event_count = 0
			var move: MoveData = fighter.character.heavy if data.tactic == SideEnemyData.Tactic.HEAVY else fighter.character.light_chain[0]
			if intent.was_pressed(Intent.Command.SPECIAL):
				move = fighter.character.technique_forward
			assert_true(move != null, str(data.tactic))
			if move != null:
				assert_gt(float(move.startup_ticks()), 0.0, str(data.tactic))
				assert_eq(ActionStarter.start_attack(attempt, fighter, move), ActionStarter.Result.STARTED)
				assert_eq(attempt.events[0].type, CombatEvent.Type.ATTACK_STARTED)
				assert_false(fighter.is_active())
				attempt.change_state(fighter, FighterState.State.IDLE)


func test_shield_controller_keeps_a_front_guard_between_attacks() -> void:
	var stage: SideLevelData = SideMode.LEVELS[1]
	var attempt: SideSimulation = SideMode.new(stage, GUARDIAN, SideLoadout.new(), true).create_simulation()
	var enemy: FighterState = attempt.fighters[2]
	attempt._place(attempt.player, Vector2(enemy.x - 80.0, enemy.y), 1)
	var controller: SideEnemyController = SideEnemyController.new(stage.enemies[1])
	var inputs: Array[Intent] = [Intent.new(), Intent.new(), Intent.new()]
	controller.produce(attempt, enemy.index, inputs[2])
	inputs[2].clear()
	controller.produce(attempt, enemy.index, inputs[2])
	assert_true(inputs[2].is_held(Intent.Command.BLOCK))
	attempt.advance(inputs)
	assert_eq(enemy.state, FighterState.State.BLOCKING)
	assert_true(CombatGeometry.faces(enemy, attempt.player))
	attempt.player.x = enemy.x + 70.0
	assert_false(CombatGeometry.faces(enemy, attempt.player))


func test_boss_seals_section_and_can_use_duel_lock_and_finisher() -> void:
	var stage: SideLevelData = FORGE
	var attempt: SideSimulation = SideMode.new(stage, GUARDIAN, SideLoadout.new(), true).create_simulation()
	var last: int = attempt.sections.size() - 1
	var boss: FighterState = attempt.fighters[1]
	assert_false(attempt.combatant_active(1))
	assert_false(attempt.gate_closed(), "the first section only asks to advance")
	for index in last:
		attempt.section_done[index] = 1
	for index in range(2, attempt.actor_count):
		attempt.kill(attempt.fighters[index], attempt.player, null)
	var neutral: Intent = Intent.new()
	attempt._place(attempt.player, Vector2(stage.enemies[0].spawn.x - 55.0, 0.0), 1)
	attempt.step(neutral, neutral)
	attempt.step(neutral, neutral)
	assert_eq(attempt.section, last)
	assert_eq(attempt.boss_index(), 1)
	assert_true(attempt.boss_engaged)
	assert_true(attempt.gate_closed())
	assert_eq(attempt.movement_bounds(attempt.player), attempt.sections[last].arena)
	assert_true(attempt.rules.wounds and attempt.rules.finishers and attempt.rules.blade_lock)
	var finishing: MoveData = attempt.player.character.heavy.duplicate() as MoveData
	finishing.can_blade_lock = true
	_begin_active(attempt, attempt.player, finishing)
	var rival_move: MoveData = boss.character.heavy.duplicate() as MoveData
	rival_move.can_blade_lock = true
	_begin_active(attempt, boss, rival_move)
	attempt.step(neutral, neutral)
	assert_true(BladeLockResolver.is_active(attempt))
	finishing.cinematic_finisher = Finisher.Kind.DASH_THROUGH
	attempt.kill(boss, attempt.player, finishing)
	assert_ne(boss.finisher_kind, Finisher.Kind.NONE)
	assert_true(attempt.cinematic_ticks > 0)
	for index in attempt.cinematic_ticks + 2:
		attempt.step(neutral, neutral)
	assert_false(attempt.gate_closed())
	assert_false(attempt.boss_engaged)
	attempt._place(attempt.player, stage.exit_area.get_center() * Vector2(1.0, 0.0), 1)
	attempt.step(neutral, neutral)
	assert_true(attempt.won)


func test_external_result_is_sealed_and_leaves_progress_empty() -> void:
	var stage: SideLevelData = SideMode.LEVELS[0].duplicate() as SideLevelData
	stage.needs_clear = false
	var kit: SideLoadout = SideLoadout.new()
	kit.powers.assign(HERON.powers)
	kit.flow_level = 7
	var mode: SideMode = SideMode.new(stage, HERON, kit, true)
	mode.progress.path = SAVE_TEST_PATH
	DirAccess.remove_absolute(SAVE_TEST_PATH)
	var attempt: SideSimulation = mode.create_simulation()
	assert_eq(attempt.player.character.id, HERON.id)
	assert_eq(attempt.player.flow_level, 7)
	attempt.section_done.fill(1)
	for section in attempt.sections:
		if section.has_loot:
			attempt._place(attempt.player, section.loot_position, 1)
			attempt.step(Intent.new(), Intent.new())
	assert_true(attempt.collected, "every section capsule taken")
	attempt._place(attempt.player, Vector2(stage.exit_area.get_center().x, 0.0), 1)
	attempt.step(Intent.new(), Intent.new())
	var notifications: Array[SideResult] = []
	mode.finished.connect(func(result: SideResult) -> void: notifications.append(result))
	mode.finish(attempt)
	mode.finish(attempt)
	assert_eq(notifications.size(), 1)
	assert_true(mode.result.won and mode.result.collected)
	assert_false(FileAccess.file_exists(SAVE_TEST_PATH))


func test_progress_migrates_by_absence_and_preserves_best_time_and_color() -> void:
	var progress: SideProgress = SideProgress.new()
	progress.path = SAVE_TEST_PATH
	DirAccess.remove_absolute(SAVE_TEST_PATH)
	assert_eq(progress.best_time(&"side_refinery"), 0)
	assert_false(progress.has_color(&"side_refinery"))
	var result: SideResult = SideResult.new()
	result.level_id = &"side_refinery"
	result.won = true
	result.ticks = 165
	assert_eq(progress.record(result), OK)
	result.ticks = 210
	result.collected = true
	assert_eq(progress.record(result), OK)
	assert_eq(progress.best_time(result.level_id), 165)
	assert_true(progress.has_color(result.level_id))
	DirAccess.remove_absolute(SAVE_TEST_PATH)


func _begin_active(sim: SideSimulation, fighter: FighterState, move: MoveData) -> void:
	ActionStarter.start_attack(sim, fighter, move)
	fighter.move_phase = FighterState.Phase.ACTIVE
	fighter.phase_ticks = 0
