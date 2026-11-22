extends TestCase

const CONFIG: CombatConfig = preload("res://data/balance/combat_config.tres")
const HARD: AiDifficultyData = preload("res://data/balance/ai/difficulty_hard.tres")
const MISSION_LIMIT: int = 60000
const DUEL_LIMIT: int = 12000
const ATTEMPTS: int = 3
const CHAPTER_ONE: Array[SagaBeat.Kind] = [SagaBeat.Kind.CUTSCENE, SagaBeat.Kind.DIALOGUE, SagaBeat.Kind.DUEL, SagaBeat.Kind.DIALOGUE]
const CHAPTER_TWO: Array[SagaBeat.Kind] = [SagaBeat.Kind.DIALOGUE, SagaBeat.Kind.INFILTRATION, SagaBeat.Kind.SPACE, SagaBeat.Kind.DIALOGUE]
const TRIALS: Array[Array] = [[&"guardian", &"refinery_platform"], [&"reaper", &"glass_salt_flats"]]


class Router:
	var screen: StringName
	var params: Dictionary = {}

	func change(to: StringName, values: Dictionary = {}) -> void:
		screen = to
		params = values


func _profile(path: int, armed: bool = false) -> StoryCampaign:
	var profile: StoryCampaign = StoryCampaign.create("Iria", path, 0, 0, 1, 1)
	if armed:
		var pistol: BlasterData = StoryCampaign.CAMPAIGN.blasters[0]
		profile.owned_blasters.append(pistol.id)
		profile.equip_blaster(pistol)
	return profile


func _state(profile: StoryCampaign, chapter: int = 0) -> SagaProgress:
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


func test_chapters_one_and_two_follow_the_script_on_both_paths() -> void:
	var data: SagaData = SagaMode.campaign_data()
	for path in 2:
		var first: Array[SagaBeat] = data.chapters[0].beats(path)
		var second: Array[SagaBeat] = data.chapters[1].beats(path)
		assert_eq(first.size(), CHAPTER_ONE.size())
		assert_eq(second.size(), CHAPTER_TWO.size())
		for index in first.size():
			assert_eq(first[index].kind, CHAPTER_ONE[index], "chapter 1 beat %d" % index)
		for index in second.size():
			assert_eq(second[index].kind, CHAPTER_TWO[index], "chapter 2 beat %d" % index)
		var trial: EncounterData = first[2].payload
		assert_eq(trial.opponent, TRIALS[path][0])
		assert_eq(trial.arena.id, TRIALS[path][1])
		assert_true(first[2].tutorial != null)
		var rescue: SagaBeat = second[1]
		assert_eq((rescue.payload as Resource).resource_path, "res://data/infiltration/missions/way_back.tres")
		assert_true(rescue.faction_look != null)
		assert_true(rescue.tutorial != null)
		assert_eq((second[2].payload as SpaceMissionData).id, &"last_escort")
		for beat in first + second:
			assert_false(beat.title_key.is_empty())
	assert_ne(data.chapters[1].aurora[1].faction_look, data.chapters[1].eclipse[1].faction_look)


func test_the_trial_duel_is_won_by_intents_on_both_paths() -> void:
	for path in 2:
		var won: bool = false
		for attempt in ATTEMPTS:
			var state: SagaProgress = _state(_profile(path))
			var duel: SagaDuel = SagaEmbeds.prepare(_beat(state, SagaBeat.Kind.DUEL), state.profile, state.space) as SagaDuel
			var setup: DuelSetup = duel.build_setup()
			setup.rules.round_intro = false
			var sim: MatchSimulation = MatchSimulation.new(CONFIG, setup.rules, setup.characters, 41 + attempt)
			sim.start_match()
			var runner: TickRunner = TickRunner.new()
			runner.start(sim, [AiController.new(HARD, setup.characters[0].ai_profile, 7 + attempt), duel.create_ai(setup.difficulty, setup.characters[1].ai_profile, 13 + attempt)])
			for tick in DUEL_LIMIT:
				runner.step_once()
				if sim.match_winner != MatchSimulation.NO_WINNER:
					break
			print("saga c1 trial path %d attempt %d winner %d ticks %d" % [path, attempt + 1, sim.match_winner, sim.tick])
			won = sim.match_winner == 0
			if won:
				break
		assert_true(won, "path %d" % path)


func test_the_rescue_is_playable_with_the_blade_and_with_a_blaster_on_both_paths() -> void:
	var best: Dictionary = SaveService.infiltration_best.duplicate(true)
	for path in 2:
		for armed in [false, true]:
			var state: SagaProgress = _state(_profile(path, armed), 1)
			var rescue: InfiltrationMode = SagaEmbeds.prepare(_beat(state, SagaBeat.Kind.INFILTRATION), state.profile, state.space) as InfiltrationMode
			assert_eq(rescue.equipment.blaster, state.profile.blaster_data() if armed else null)
			var outcomes: Array[bool] = []
			rescue.infiltration_finished.connect(func(won: bool) -> void: outcomes.append(won))
			var sim: BlasterOpsSimulation = rescue.create_simulation()
			var route: InfiltrationRoute = InfiltrationRoute.new(sim)
			var enemies: BlasterOpsMissionController = BlasterOpsMissionController.new(sim.map, sim.targets.size())
			var allies: InfiltrationEscortController = InfiltrationEscortController.new(sim)
			for tick in MISSION_LIMIT:
				sim.step(route.produce(sim), enemies.produce_all(sim), allies.produce_all(sim))
				if sim.mission.outcome != InfiltrationMissionState.Outcome.ACTIVE:
					break
			rescue.finish(sim)
			assert_eq(outcomes, [true], "path %d armed %s outcome %s" % [path, armed, sim.mission.outcome])
	assert_eq(SaveService.infiltration_best, best, "Saga runs never touch the Operations records")


func test_the_evacuation_escort_is_completed_by_the_flight_pilot() -> void:
	for path in 2:
		var state: SagaProgress = _state(_profile(path), 1)
		var flight: SpaceMode = SagaEmbeds.prepare(_beat(state, SagaBeat.Kind.SPACE), state.profile, state.space) as SpaceMode
		var sim: SpaceSimulation = flight.create_simulation()
		var ai: SpaceEnemyController = SpaceEnemyController.new(sim.ships.size())
		var pilot: SpaceMissionPilot = SpaceMissionPilot.new()
		for tick in Ticks.from_seconds(sim.mission.data.limit_seconds) + 1:
			sim.step(ai.produce_all(sim, pilot.produce(sim)))
			if sim.mission.outcome != SpaceMissionState.Outcome.ACTIVE:
				break
		assert_eq(sim.mission.outcome, SpaceMissionState.Outcome.COMPLETED, "path %d" % path)


func test_a_lost_trial_can_be_retried_and_rewards_come_once_per_chapter() -> void:
	var busy: bool = SceneRouter._busy
	SceneRouter._busy = true
	var router: Router = Router.new()
	var state: SagaProgress = _state(_profile(0))
	var mode: SagaMode = SagaMode.new(state)
	mode.navigate = router.change
	var points: int = state.profile.skill_points
	while state.beat().kind != SagaBeat.Kind.DUEL:
		state.advance(state.beat())
	var trial: SagaBeat = state.beat()
	mode.launch()
	(mode.running as SagaDuel).finished.emit(false)
	assert_eq(router.screen, &"saga_hub")
	assert_eq(router.params.get("page"), SagaMode.Page.RESULT)
	assert_false(mode.won)
	assert_true(state.beat() == trial, "a defeat keeps the beat")
	assert_eq(state.profile.skill_points, points)
	mode.launch()
	(mode.running as SagaDuel).finished.emit(true)
	assert_true(mode.won)
	assert_true(state.beat() != trial)
	var win: int = StoryCampaign.CAMPAIGN.skill_points_win
	assert_eq(state.profile.skill_points, points + win, "first ground victory of chapter 1")
	mode.show_hub()
	assert_eq(router.params.get("page"), SagaMode.Page.HUB)
	while state.chapter_index < 2:
		var beat: SagaBeat = state.beat()
		state.advance(beat, (beat.payload as SagaChoice).options[0].id if beat.kind == SagaBeat.Kind.CHOICE else &"")
	assert_eq(state.profile.skill_points, points + win * 2, "once more for chapter 2, never twice in a chapter")
	SagaMode.release()
	SceneRouter._busy = busy
