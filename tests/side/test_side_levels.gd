extends TestCase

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
	assert_eq(tactics.size(), SideEnemyData.Tactic.BOSS + 1, "the menu levels use the six original profiles; the new ones enter with the long levels")


func test_all_four_levels_can_be_cleared_by_intents() -> void:
	for stage in SideMode.LEVELS:
		var mode: SideMode = SideMode.new(stage, HERON, SideLoadout.new(), true)
		var attempt: SideSimulation = mode.create_simulation()
		var pilot: SideRoutePilot = SideRoutePilot.new()
		var intents: Array[Intent] = []
		var enemies: Array[SideEnemyController] = []
		for i in attempt.actor_count:
			intents.append(Intent.new())
		for enemy in stage.enemies:
			enemies.append(SideEnemyController.new(enemy))
		for tick in 5400:
			for index in enemies.size():
				if stage.enemies[index].tactic != SideEnemyData.Tactic.BOSS:
					enemies[index].produce(attempt, index + 1, intents[index + 1])
			pilot.plan(attempt, intents[0])
			attempt.advance(intents)
			if attempt.completed:
				break
		assert_true(attempt.won, "%s x=%.1f y=%.1f hp=%.1f foes=%d falls=%d" % [stage.id, attempt.player.x, attempt.player.y, attempt.player.health, attempt.living_enemies(), attempt.pit_falls])
		assert_gt(float(pilot.attacks), 0.0, String(stage.id))


func test_each_enemy_starts_a_move_before_it_can_connect() -> void:
	for stage in SideMode.LEVELS:
		var attempt: SideSimulation = SideMode.new(stage, GUARDIAN, SideLoadout.new(), true).create_simulation()
		for index in stage.enemies.size():
			var data: SideEnemyData = stage.enemies[index]
			if data.tactic == SideEnemyData.Tactic.BOSS:
				continue
			var fighter: FighterState = attempt.fighters[index + 1]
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
	var stage: SideLevelData = SideMode.LEVELS[3]
	var attempt: SideSimulation = SideMode.new(stage, GUARDIAN, SideLoadout.new(), true).create_simulation()
	var boss: FighterState = attempt.fighters[1]
	assert_true(attempt.gate_closed())
	assert_false(attempt.combatant_active(1))
	for index in range(2, attempt.actor_count):
		attempt.kill(attempt.fighters[index], attempt.player, null)
	var neutral: Intent = Intent.new()
	attempt._place(attempt.player, Vector2(boss.x - 55.0, 0.0), 1)
	attempt.step(neutral, neutral)
	assert_true(attempt.boss_engaged)
	assert_eq(attempt.movement_bounds(attempt.player), stage.boss_section)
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
	assert_eq(boss.finisher_kind, Finisher.Kind.DASH_THROUGH)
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
	attempt._place(attempt.player, stage.loot_position, 1)
	attempt.step(Intent.new(), Intent.new())
	assert_true(attempt.collected)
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
