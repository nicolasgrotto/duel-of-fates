extends TestCase

const CONFIG: CombatConfig = preload("res://data/balance/combat_config.tres")
const HARD: AiDifficultyData = preload("res://data/balance/ai/difficulty_hard.tres")
const SIDE_RUNNER = preload("res://tests/side/side_level_runner.gd")
const SIDE_MENU_MODEL = preload("res://screens/side/side_menu_model.gd")
const MISSION_LIMIT: int = 60000
const DUEL_LIMIT: int = 12000
const ATTEMPTS: int = 3
const CHAPTER_THREE: Array[SagaBeat.Kind] = [SagaBeat.Kind.DIALOGUE, SagaBeat.Kind.SIDE, SagaBeat.Kind.DUEL, SagaBeat.Kind.CHOICE]
const CHAPTER_FOUR: Array[SagaBeat.Kind] = [SagaBeat.Kind.INCURSION, SagaBeat.Kind.SPACE, SagaBeat.Kind.DIALOGUE]
const GUARDS: Array[StringName] = [&"wasp", &"heron"]
const LINES: Array[Array] = [["SAGA_C5_DIALOGUE_A1", "SAGA_C5_DIALOGUE_A2"], ["SAGA_C5_DIALOGUE_E1", "SAGA_C5_DIALOGUE_E2"]]


func _profile(path: int, style: int = 0, armed: bool = false) -> StoryCampaign:
	var profile: StoryCampaign = StoryCampaign.create("Iria", path, style, 0, 1, 1)
	if armed:
		var pistol: BlasterData = StoryCampaign.CAMPAIGN.blasters[0]
		profile.owned_blasters.append(pistol.id)
		profile.equip_blaster(pistol)
	return profile


func _state(profile: StoryCampaign, chapter: int) -> SagaProgress:
	var state: SagaProgress = SagaProgress.new(SagaMode.campaign_data(), "")
	state.open_profile(profile)
	state.chapter_index = chapter
	state.beat_index = 0
	return state


func _beat(state: SagaProgress, kind: SagaBeat.Kind) -> SagaBeat:
	for beat in state.chapter().beats(state.profile.path):
		if beat.kind == kind:
			return beat
	return null


func test_chapters_three_and_four_follow_the_script_on_both_paths() -> void:
	var data: SagaData = SagaMode.campaign_data()
	assert_true(data.chapters[2].milestone)
	assert_false(data.chapters[3].milestone)
	for path in 2:
		var third: Array[SagaBeat] = data.chapters[2].beats(path)
		var fourth: Array[SagaBeat] = data.chapters[3].beats(path)
		assert_eq(third.size(), CHAPTER_THREE.size())
		assert_eq(fourth.size(), CHAPTER_FOUR.size())
		for index in third.size():
			assert_eq(third[index].kind, CHAPTER_THREE[index], "chapter 3 beat %d" % index)
		for index in fourth.size():
			assert_eq(fourth[index].kind, CHAPTER_FOUR[index], "chapter 4 beat %d" % index)
		var climb: SideLevelData = third[1].payload
		assert_eq(climb.id, &"side_rooftops_saga")
		assert_eq(climb.sections.size(), 3, "the terrace belongs to the next beat")
		assert_eq(SIDE_MENU_MODEL.boss_of(climb), null)
		var guard: EncounterData = third[2].payload
		assert_eq(guard.opponent, GUARDS[path])
		assert_eq(guard.arena.id, &"neon_rooftop")
		assert_eq((fourth[0].payload as Resource).resource_path, "res://data/blaster_ops/missions/breach_line.tres")
		assert_true(fourth[0].faction_look != null)
		assert_eq((fourth[1].payload as SpaceMissionData).id, &"cut_network")
	assert_false(SideMode.LEVELS.has(load("res://data/side/levels/suspended_rooftops_saga.tres")), "the Saga variation stays out of the menu")


func test_the_climb_is_cleared_by_every_story_style_and_both_paths() -> void:
	var runs: Array = []
	for style in StoryCampaign.CAMPAIGN.styles.size():
		runs.append([0, style, false])
	runs.append([1, 0, false])
	runs.append([1, 0, true])
	for spec in runs:
		var state: SagaProgress = _state(_profile(spec[0], spec[1], spec[2]), 2)
		var mode: SideMode = SagaEmbeds.prepare(_beat(state, SagaBeat.Kind.SIDE), state.profile, state.space) as SideMode
		assert_true(mode.external)
		var run: Dictionary = SIDE_RUNNER.clear(mode)
		var attempt: SideSimulation = run["sim"]
		print("saga c3 climb path %d style %d armed %s ticks=%d retries=%d" % [spec[0], spec[1], spec[2], run["ticks"], run["retries"]])
		assert_true(run["won"], "path %d style %d x=%.1f section=%d" % [spec[0], spec[1], attempt.player.x, attempt.section])


func test_the_rooftop_guard_duel_is_won_by_intents_on_both_paths() -> void:
	for path in 2:
		var won: bool = false
		for attempt in ATTEMPTS:
			var state: SagaProgress = _state(_profile(path), 2)
			var duel: SagaDuel = SagaEmbeds.prepare(_beat(state, SagaBeat.Kind.DUEL), state.profile, state.space) as SagaDuel
			var setup: DuelSetup = duel.build_setup()
			setup.rules.round_intro = false
			var sim: MatchSimulation = MatchSimulation.new(CONFIG, setup.rules, setup.characters, 53 + attempt)
			sim.start_match()
			var runner: TickRunner = TickRunner.new()
			runner.start(sim, [AiController.new(HARD, setup.characters[0].ai_profile, 9 + attempt), duel.create_ai(setup.difficulty, setup.characters[1].ai_profile, 17 + attempt)])
			for tick in DUEL_LIMIT:
				runner.step_once()
				if sim.match_winner != MatchSimulation.NO_WINNER:
					break
			print("saga c3 guard path %d attempt %d winner %d ticks %d" % [path, attempt + 1, sim.match_winner, sim.tick])
			won = sim.match_winner == 0
			if won:
				break
		assert_true(won, "path %d" % path)


func test_both_route_choices_set_the_flag_shape_chapter_five_and_open_the_milestone() -> void:
	for path in 2:
		for option in [&"shared", &"sealed"]:
			var state: SagaProgress = _state(_profile(path), 2)
			var points: int = state.profile.skill_points
			var slots: int = state.profile.slots_open
			while state.chapter_index == 2:
				var beat: SagaBeat = state.beat()
				assert_eq(state.advance(beat, option if beat.kind == SagaBeat.Kind.CHOICE else &""), OK)
			assert_true(state.flags().has("c3_routes=%s" % option))
			assert_eq(state.profile.skill_points, points + StoryCampaign.CAMPAIGN.skill_points_win + StoryCampaign.CAMPAIGN.skill_points_milestone)
			assert_eq(state.profile.slots_open, slots + 1, "the milestone opens a power slot")
			while state.chapter_index < 4:
				state.advance(state.beat())
			var mode: SagaMode = SagaMode.new(state)
			var talk: EncounterData = mode.filtered(state.beat().payload as EncounterData)
			var keys: Array = talk.before.map(func(line: DialogueLine) -> String: return line.text_key)
			var wanted: String = LINES[path][0 if option == &"shared" else 1]
			var other: String = LINES[path][1 if option == &"shared" else 0]
			assert_true(keys.has(wanted), "path %d %s" % [path, option])
			assert_false(keys.has(other))


func test_the_assault_and_the_interception_are_playable_with_or_without_a_blaster() -> void:
	var best: Dictionary = SaveService.incursion_best.duplicate(true)
	for path in 2:
		for armed in [false, true]:
			var state: SagaProgress = _state(_profile(path, 0, armed), 3)
			var assault: BlasterOpsMode = SagaEmbeds.prepare(_beat(state, SagaBeat.Kind.INCURSION), state.profile, state.space) as BlasterOpsMode
			var outcomes: Array[bool] = []
			assault.finished.connect(func(result: BlasterOpsMissionResult) -> void: outcomes.append(result.won))
			var sim: BlasterOpsSimulation = assault.create_simulation()
			var pilot: BlasterOpsMissionPilot = BlasterOpsMissionPilot.new(sim)
			var enemies: BlasterOpsMissionController = BlasterOpsMissionController.new(sim.map, sim.targets.size())
			var allies: InfiltrationEscortController = InfiltrationEscortController.new(sim)
			for tick in MISSION_LIMIT:
				sim.step(pilot.produce(sim), enemies.produce_all(sim), allies.produce_all(sim))
				if sim.mission.outcome != InfiltrationMissionState.Outcome.ACTIVE:
					break
			assault.finish(sim)
			assert_eq(outcomes, [true], "path %d armed %s outcome %s" % [path, armed, sim.mission.outcome])
		var state: SagaProgress = _state(_profile(path), 3)
		var flight: SpaceMode = SagaEmbeds.prepare(_beat(state, SagaBeat.Kind.SPACE), state.profile, state.space) as SpaceMode
		var space: SpaceSimulation = flight.create_simulation()
		var ai: SpaceEnemyController = SpaceEnemyController.new(space.ships.size())
		var flyer: SpaceMissionPilot = SpaceMissionPilot.new()
		for tick in Ticks.from_seconds(space.mission.data.limit_seconds) + 1:
			space.step(ai.produce_all(space, flyer.produce(space)))
			if space.mission.outcome != SpaceMissionState.Outcome.ACTIVE:
				break
		assert_eq(space.mission.outcome, SpaceMissionState.Outcome.COMPLETED, "path %d interception" % path)
	assert_eq(SaveService.incursion_best, best)
