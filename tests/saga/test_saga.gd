extends TestCase

const SAVE_PATH: String = "user://test_saga_progress.cfg"
const WAY_OUT: int = 4
const ORDER: Array[SagaBeat.Kind] = [
	SagaBeat.Kind.DIALOGUE, SagaBeat.Kind.INFILTRATION, SagaBeat.Kind.INCURSION, SagaBeat.Kind.SPACE,
	SagaBeat.Kind.SIDE, SagaBeat.Kind.DUEL, SagaBeat.Kind.HUNT, SagaBeat.Kind.CHOICE,
]
const MISSION_LIMIT: int = 60000
const SIDE_LIMIT: int = 5400
const SIDE_RUNNER = preload("res://tests/side/side_level_runner.gd")


func _profile(path: int = 0, style: int = 0, armed: bool = false) -> StoryCampaign:
	var profile: StoryCampaign = StoryCampaign.create("Iria", path, style, 0, 1, 1)
	if armed:
		var pistol: BlasterData = StoryCampaign.CAMPAIGN.blasters[0]
		if not profile.owns_blaster(pistol):
			profile.owned_blasters.append(pistol.id)
		profile.equip_blaster(pistol)
	return profile


func _state(profile: StoryCampaign, path: String = "") -> SagaProgress:
	var result: SagaProgress = SagaProgress.new(SagaMode.campaign_data(), path)
	result.open_profile(profile)
	_at_way_out(result)
	return result


func _at_way_out(state: SagaProgress) -> void:
	state.chapter_index = WAY_OUT
	state.beat_index = 0
	state.save()


func test_vertical_slice_has_the_same_beat_types_for_both_paths() -> void:
	var chapter: SagaChapter = SagaMode.campaign_data().chapters[WAY_OUT]
	for path in 2:
		var beats: Array[SagaBeat] = chapter.beats(path)
		assert_eq(beats.size(), ORDER.size())
		for index in ORDER.size():
			var beat: SagaBeat = beats[index]
			assert_eq(beat.kind, ORDER[index])
			assert_true(beat.payload != null)
			assert_true(not beat.title_key.is_empty())
			assert_true(not beat.brief_key.is_empty())
			assert_eq(beat.tutorial != null, index in range(1, 7))
	var amber: InfiltrationFactionLook = chapter.aurora[1].faction_look
	var blue: InfiltrationFactionLook = chapter.eclipse[1].faction_look
	assert_true(amber.guards != blue.guards)
	assert_true(amber.captives != blue.captives)
	var eclipse_hunt: HuntData = chapter.eclipse[6].payload as HuntData
	assert_eq(eclipse_hunt.opponent, &"bastion")


func test_progress_resumes_every_beat_and_pays_each_reward_once() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	var classic: Dictionary = SaveService.campaign.duplicate(true)
	var state: SagaProgress = SagaProgress.new(SagaMode.campaign_data(), SAVE_PATH)
	state.read()
	assert_eq(state.profile, null)
	var profile: StoryCampaign = _profile(1, 0, true)
	assert_eq(state.open_profile(profile), OK)
	_at_way_out(state)
	var available: int = profile.free_points
	var credits: int = profile.credits
	for index in ORDER.size():
		var resumed: SagaProgress = SagaProgress.new(SagaMode.campaign_data(), SAVE_PATH)
		resumed.read()
		assert_eq(resumed.error, OK)
		assert_eq(resumed.beat().kind, ORDER[index])
		assert_eq(resumed.profile.name, profile.name)
		assert_true(resumed.profile.blaster_equipped())
		var expected: SagaBeat = resumed.beat()
		var selected: StringName = &"private" if expected.kind == SagaBeat.Kind.CHOICE else &""
		assert_eq(resumed.advance(expected, selected), OK)
		assert_eq(resumed.advance(expected, selected), ERR_INVALID_PARAMETER)
	state.read()
	assert_eq(state.chapter().id, &"c6", "the Way Out leads to chapter 6")
	assert_eq(state.choices[&"names"], &"private")
	assert_eq(state.profile.skill_points, StoryCampaign.CAMPAIGN.skill_points_win)
	assert_eq(state.profile.credits, credits + StoryCampaign.CAMPAIGN.credits_win)
	assert_eq(state.profile.free_points, available + 2)
	assert_eq(SaveService.campaign, classic)
	DirAccess.remove_absolute(SAVE_PATH)


func test_tutorial_exit_retry_and_stale_results_do_not_move_the_beat() -> void:
	var state: SagaProgress = _state(_profile())
	var mode: SagaMode = SagaMode.new(state)
	assert_eq(state.advance(state.beat()), OK)
	assert_true(mode.tutorial_available())
	assert_eq(state.record_visit(state.beat().kind), OK)
	assert_false(mode.tutorial_available())
	assert_true(mode._apply_result(true, mode._attempt, true))
	assert_eq(state.beat().kind, SagaBeat.Kind.INFILTRATION)
	assert_true(mode._apply_result(false, mode._attempt, false))
	assert_eq(state.beat().kind, SagaBeat.Kind.INFILTRATION)
	var ticket: int = mode._attempt
	assert_true(mode._apply_result(true, ticket, false))
	assert_false(mode._apply_result(true, ticket, false))
	assert_eq(state.beat().kind, SagaBeat.Kind.INCURSION)
	assert_eq(state.profile.skill_points, StoryCampaign.CAMPAIGN.skill_points_win)


func test_modes_receive_the_created_protagonist_and_mode_specific_equipment() -> void:
	for path in 2:
		var profile: StoryCampaign = _profile(path, 0, path == 1)
		var state: SagaProgress = _state(profile)
		var chapter: SagaChapter = state.chapter()
		var beats: Array[SagaBeat] = chapter.beats(path)
		for index in [1, 2]:
			var operations: InfiltrationMode = SagaEmbeds.prepare(beats[index], profile, state.space) as InfiltrationMode
			assert_true(operations.external)
			assert_eq(operations.character.name_key, profile.name)
			assert_eq(operations.mission_look().blade_color, profile.blade_color())
			assert_eq(operations.equipment.blaster, profile.blaster_data() if profile.blaster_equipped() else null)
		var side: SideMode = SagaEmbeds.prepare(beats[4], profile, state.space) as SideMode
		assert_true(side.external)
		assert_eq(side.character.name_key, profile.name)
		assert_eq(side.loadout.powers, profile.equipped_powers())
		assert_eq(side.loadout.blade_color, profile.blade_color())
		for index in [5, 6]:
			var duel: SagaDuel = SagaEmbeds.prepare(beats[index], profile, state.space) as SagaDuel
			var setup: DuelSetup = duel.build_setup()
			assert_eq(setup.characters[0].name_key, profile.name)
			assert_eq(setup.characters[0].powers, profile.equipped_powers())
			assert_eq(setup.blade_colors[0], profile.blade_color())
		state.space.record(&"open_corridor", 120, 1)
		state.space.select_ship(SpaceProgress.SHIPS[1].id)
		assert_true(state.space.buy(0))
		var flight: SpaceMode = SagaEmbeds.prepare(beats[3], profile, state.space) as SpaceMode
		assert_true(flight.external)
		assert_eq(flight.loadout.ship, SpaceProgress.SHIPS[1])
		assert_eq(flight.loadout.weapon_level, 1)


func test_infiltration_and_defense_are_playable_with_or_without_a_blaster() -> void:
	var best_rescue: Dictionary = SaveService.infiltration_best.duplicate(true)
	var best_defense: Dictionary = SaveService.incursion_best.duplicate(true)
	for path in 2:
		var profile: StoryCampaign = _profile(path, 0, path == 1)
		var state: SagaProgress = _state(profile)
		var beats: Array[SagaBeat] = state.chapter().beats(path)
		var rescue: InfiltrationMode = SagaEmbeds.prepare(beats[1], profile, state.space) as InfiltrationMode
		var defense: BlasterOpsMode = SagaEmbeds.prepare(beats[2], profile, state.space) as BlasterOpsMode
		var outcomes: Array[bool] = []
		rescue.infiltration_finished.connect(func(won: bool) -> void: outcomes.append(won))
		defense.finished.connect(func(result: BlasterOpsMissionResult) -> void: outcomes.append(result.won))
		var rescue_sim: BlasterOpsSimulation = _play_operations(rescue, false)
		var defense_sim: BlasterOpsSimulation = _play_operations(defense, true)
		rescue.finish(rescue_sim)
		defense.finish(defense_sim)
		assert_eq(outcomes, [true, true], "route %d rescue %s defense %s" % [path, rescue_sim.mission.outcome, defense_sim.mission.outcome])
	assert_eq(SaveService.infiltration_best, best_rescue)
	assert_eq(SaveService.incursion_best, best_defense)


func _play_operations(mode: InfiltrationMode, incursion: bool) -> BlasterOpsSimulation:
	var sim: BlasterOpsSimulation = mode.create_simulation()
	var defense: BlasterOpsMissionPilot = BlasterOpsMissionPilot.new(sim) if incursion else null
	var rescue: InfiltrationRoute = InfiltrationRoute.new(sim) if not incursion else null
	var enemies: BlasterOpsMissionController = BlasterOpsMissionController.new(sim.map, sim.targets.size())
	var allies: InfiltrationEscortController = InfiltrationEscortController.new(sim)
	for tick in MISSION_LIMIT:
		var command: InfiltrationIntent = defense.produce(sim) if incursion else rescue.produce(sim)
		sim.step(command, enemies.produce_all(sim), allies.produce_all(sim))
		if sim.mission.outcome != InfiltrationMissionState.Outcome.ACTIVE:
			break
	return sim


func test_the_hangar_level_is_clearable_for_each_story_style() -> void:
	var runs: Array = []
	for style in StoryCampaign.CAMPAIGN.styles.size():
		runs.append([0, style, false])
	runs.append([1, 0, false])
	runs.append([1, 0, true])
	runs.append([0, 0, true])
	for run_spec in runs:
		var profile: StoryCampaign = _profile(run_spec[0], run_spec[1], run_spec[2])
		var state: SagaProgress = _state(profile)
		var beats: Array[SagaBeat] = state.chapter().beats(run_spec[0])
		var mode: SideMode = SagaEmbeds.prepare(beats[4], profile, state.space) as SideMode
		var run: Dictionary = SIDE_RUNNER.clear(mode)
		var attempt: SideSimulation = run["sim"]
		assert_true(run["won"], "path %d style %d armed %s x=%.1f y=%.1f hp=%.1f" % [run_spec[0], run_spec[1], run_spec[2], attempt.player.x, attempt.player.y, attempt.player.health])


func test_practice_walks_every_step_without_touching_a_save() -> void:
	var state: SagaProgress = _state(_profile())
	var saved: Dictionary = state.capture()
	var practice: SagaPractice = SagaPractice.new()
	assert_eq(practice.step, SagaPractice.Step.HUB)
	assert_false(practice.start(), "the hub step comes first")
	practice.inspect()
	assert_eq(practice.step, SagaPractice.Step.BRIEFING)
	assert_true(practice.start(), "equipment is optional")
	assert_eq(practice.step, SagaPractice.Step.FIGHT)
	practice.finish(false)
	assert_eq(practice.step, SagaPractice.Step.RESULT)
	practice.next()
	assert_eq(practice.step, SagaPractice.Step.RESULT, "a lost attempt does not move on")
	assert_true(practice.start())
	var duel: SagaDuel = SagaDuel.new(LessonMode.new(SagaMode.practice_lesson()), practice.profile)
	var setup: DuelSetup = duel.build_setup()
	var sim: MatchSimulation = MatchSimulation.new(DuelMode.CONFIG, setup.rules, setup.characters, setup.match_seed)
	sim.start_match()
	var training: TrainingConfig = LessonMode.TRAINING
	var dummy: DummyController = DummyController.new(training)
	var task: DuelObjective = duel.create_objective(dummy)
	var movement: Intent = Intent.new()
	var defense: Intent = Intent.new()
	for tick in 960:
		movement.move_x = 1 if absf(sim.fighters[1].x - sim.fighters[0].x) > 60.0 else 0
		movement.pressed = Intent.Command.LIGHT if tick % 50 == 0 else 0
		sim.step(movement, defense)
		TickRunner.advance_objective(sim, task)
		if task.done:
			break
	assert_true(task.done)
	duel.finished.connect(practice.finish)
	duel.finish(0, sim, 0.0)
	assert_eq(practice.step, SagaPractice.Step.RESULT)
	assert_true(practice.won)
	practice.next()
	assert_eq(practice.step, SagaPractice.Step.DONE)
	assert_eq(state.capture(), saved)

func test_hunt_reports_a_defeat_if_the_condition_was_missed() -> void:
	var profile: StoryCampaign = _profile(1)
	var state: SagaProgress = _state(profile)
	var adapter: SagaDuel = SagaEmbeds.prepare(state.chapter().eclipse[6], profile, state.space) as SagaDuel
	var setup: DuelSetup = adapter.build_setup()
	var tracker: HuntTracker = (adapter.original as HuntMode).tracker
	var host: MatchSimulation = MatchSimulation.new(DuelMode.CONFIG, setup.rules, setup.characters, setup.match_seed)
	var results: Array[bool] = []
	var best: Dictionary = SaveService.hunt_best.duplicate(true)
	var unlocks: Dictionary = SaveService.unlocked.duplicate(true)
	adapter.finished.connect(func(won: bool) -> void: results.append(won))
	adapter.finish(0, host, 3.0)
	adapter.finish(0, host, 3.0)
	assert_eq(results, [false])
	adapter.build_setup()
	tracker = (adapter.original as HuntMode).tracker
	for index in tracker.hunt.condition.count:
		var parry: CombatEvent = CombatEvent.new()
		parry.type = CombatEvent.Type.PERFECT_PARRY
		parry.target = 0
		parry.source = 1
		parry.heavy = true
		tracker.on_event(parry, host)
	adapter.finish(0, host, 3.0)
	assert_eq(results, [false, true])
	assert_eq(SaveService.hunt_best, best)
	assert_eq(SaveService.unlocked, unlocks)


func test_side_retry_restores_the_checkpoint_in_the_same_attempt_flow() -> void:
	var profile: StoryCampaign = _profile()
	var state: SagaProgress = _state(profile)
	var mode: SideMode = SagaEmbeds.prepare(state.chapter().aurora[4], profile, state.space) as SideMode
	var attempt: SideSimulation = mode.create_simulation()
	var checkpoint: Vector2 = mode.data.checkpoints[0]
	attempt.player.x = checkpoint.x
	attempt.player.y = checkpoint.y
	attempt.step(Intent.new(), Intent.new())
	assert_eq(attempt.checkpoint, 0)
	mode.remember_checkpoint(attempt)
	var health: float = attempt.player.health
	attempt.player.health = 1.0
	attempt.player.y = mode.data.world_bounds.position.y - 1.0
	attempt.player.on_ground = false
	attempt.step(Intent.new(), Intent.new())
	mode.finish(attempt)
	assert_false(mode.result.won)
	var saved: Dictionary = mode.result.checkpoint_state
	var repeat: SideSimulation = mode.create_simulation(saved)
	assert_eq(repeat.checkpoint, 0)
	assert_eq(repeat.player.x, checkpoint.x)
	assert_eq(repeat.player.health, health)
	assert_false(repeat.completed)
