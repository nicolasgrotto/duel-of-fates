extends TestCase

const HARD: AiDifficultyData = preload("res://data/balance/ai/difficulty_hard.tres")
const CONFIG: CombatConfig = preload("res://data/balance/combat_config.tres")
const SIDE_RUNNER = preload("res://tests/side/side_level_runner.gd")
const HUB_MODEL = preload("res://screens/saga/saga_hub_model.gd")
const MISSION_LIMIT: int = 60000
const HUNT_LIMIT: int = 12000
const ATTEMPTS: int = 3
const CHAPTER_SIX: Array[SagaBeat.Kind] = [SagaBeat.Kind.DIALOGUE, SagaBeat.Kind.INCURSION, SagaBeat.Kind.CHOICE]
const CHAPTER_SEVEN: Array[SagaBeat.Kind] = [SagaBeat.Kind.SPACE, SagaBeat.Kind.SIDE, SagaBeat.Kind.HUNT, SagaBeat.Kind.DIALOGUE]
const HUNTS: Array[StringName] = [&"ember_gate", &"heron_gate"]
const SIX: int = 5
const SEVEN: int = 6
const NINE: int = 8
const SIX_LINES: Array[Array] = [["SAGA_C6_SHARED_LINE_A3", "SAGA_C6_SHARED_LINE_A4"], ["SAGA_C6_SHARED_LINE_E3", "SAGA_C6_SHARED_LINE_E4"]]
const SEVEN_LINES: Array[Array] = [["SAGA_C7_SUMMONS_A3", "SAGA_C7_SUMMONS_A4"], ["SAGA_C7_SUMMONS_E3", "SAGA_C7_SUMMONS_E4"]]
const NOTES: Array[String] = ["JOINT", "COMMAND"]
const CHAPTER_SEVEN_POINTS: Dictionary = {&"health": 3, &"blade": 3, &"defense": 3, &"vigor": 2, &"agility": 2}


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


func _keys(state: SagaProgress, encounter: EncounterData) -> Array:
	return SagaMode.new(state).filtered(encounter).before.map(func(line: DialogueLine) -> String: return line.text_key)


func test_chapters_six_and_seven_follow_the_script_on_both_paths() -> void:
	var data: SagaData = SagaMode.campaign_data()
	assert_true(data.chapters[SIX].milestone)
	assert_false(data.chapters[SEVEN].milestone)
	for path in 2:
		var sixth: Array[SagaBeat] = data.chapters[SIX].beats(path)
		var seventh: Array[SagaBeat] = data.chapters[SEVEN].beats(path)
		assert_eq(sixth.size(), CHAPTER_SIX.size())
		assert_eq(seventh.size(), CHAPTER_SEVEN.size())
		for index in sixth.size():
			assert_eq(sixth[index].kind, CHAPTER_SIX[index], "chapter 6 beat %d" % index)
		for index in seventh.size():
			assert_eq(seventh[index].kind, CHAPTER_SEVEN[index], "chapter 7 beat %d" % index)
		assert_eq((sixth[1].payload as Resource).resource_path, "res://data/blaster_ops/missions/ally_corridor.tres")
		assert_true(sixth[1].faction_look != null)
		assert_eq((seventh[0].payload as SpaceMissionData).id, &"tide_iron")
		var deck: SideLevelData = seventh[1].payload
		assert_eq(deck.id, &"side_deck", "the real Deck replaced the provisional Forge")
		assert_eq((seventh[2].payload as HuntData).id, HUNTS[path])
		assert_eq(seventh[1].brief_notes.size(), 2)


func test_the_escort_and_the_cruiser_are_playable_with_or_without_a_blaster() -> void:
	var best: Dictionary = SaveService.incursion_best.duplicate(true)
	for path in 2:
		for armed in [false, true]:
			var state: SagaProgress = _state(_profile(path, 0, armed), SIX)
			var escort: BlasterOpsMode = SagaEmbeds.prepare(_beat(state, SagaBeat.Kind.INCURSION), state.profile, state.space) as BlasterOpsMode
			var outcomes: Array[bool] = []
			escort.finished.connect(func(result: BlasterOpsMissionResult) -> void: outcomes.append(result.won))
			var sim: BlasterOpsSimulation = escort.create_simulation()
			var pilot: BlasterOpsMissionPilot = BlasterOpsMissionPilot.new(sim)
			var enemies: BlasterOpsMissionController = BlasterOpsMissionController.new(sim.map, sim.targets.size())
			var allies: InfiltrationEscortController = InfiltrationEscortController.new(sim)
			var ticks: int = 0
			for tick in MISSION_LIMIT:
				sim.step(pilot.produce(sim), enemies.produce_all(sim), allies.produce_all(sim))
				ticks = tick + 1
				if sim.mission.outcome != InfiltrationMissionState.Outcome.ACTIVE:
					break
			escort.finish(sim)
			print("saga c6 escort path %d armed %s ticks=%d" % [path, armed, ticks])
			assert_eq(outcomes, [true], "path %d armed %s outcome %s" % [path, armed, sim.mission.outcome])
		var state: SagaProgress = _state(_profile(path), SEVEN)
		var flight: SpaceMode = SagaEmbeds.prepare(_beat(state, SagaBeat.Kind.SPACE), state.profile, state.space) as SpaceMode
		var space: SpaceSimulation = flight.create_simulation()
		var ai: SpaceEnemyController = SpaceEnemyController.new(space.ships.size())
		var flyer: SpaceMissionPilot = SpaceMissionPilot.new()
		for tick in Ticks.from_seconds(space.mission.data.limit_seconds) + 1:
			space.step(ai.produce_all(space, flyer.produce(space)))
			if space.mission.outcome != SpaceMissionState.Outcome.ACTIVE:
				break
		print("saga c7 cruiser path %d outcome %s" % [path, space.mission.outcome])
		assert_eq(space.mission.outcome, SpaceMissionState.Outcome.COMPLETED, "path %d cruiser" % path)
	assert_eq(SaveService.incursion_best, best)


func test_both_civil_line_choices_set_the_flag_open_the_milestone_and_shape_chapter_seven() -> void:
	for path in 2:
		for option in [&"joint", &"command"]:
			for routes in [&"shared", &"sealed"]:
				var state: SagaProgress = _state(_profile(path), SIX)
				state.choices[&"routes"] = routes
				var opening: Array = _keys(state, state.beat().payload as EncounterData)
				assert_true(opening.has(SIX_LINES[path][0 if routes == &"shared" else 1]), "path %d routes %s" % [path, routes])
				assert_false(opening.has(SIX_LINES[path][1 if routes == &"shared" else 0]))
				var points: int = state.profile.skill_points
				var slots: int = state.profile.slots_open
				while state.chapter_index == SIX:
					var beat: SagaBeat = state.beat()
					assert_eq(state.advance(beat, option if beat.kind == SagaBeat.Kind.CHOICE else &""), OK)
				assert_true(state.flags().has("c6_line=%s" % option))
				assert_eq(state.profile.skill_points, points + StoryCampaign.CAMPAIGN.skill_points_win + StoryCampaign.CAMPAIGN.skill_points_milestone)
				assert_eq(state.profile.slots_open, slots + 1, "the milestone opens a power slot")
				var model = HUB_MODEL.new(state)
				var suffix: String = "A" if path == 0 else "E"
				var wanted: String = "SAGA_C7_DECK_%s_%s" % [NOTES[0 if option == &"joint" else 1], suffix]
				var other: String = "SAGA_C7_DECK_%s_%s" % [NOTES[1 if option == &"joint" else 0], suffix]
				var brief: String = model.brief(_beat(state, SagaBeat.Kind.SIDE))
				assert_eq(brief, tr("SAGA_C7_DECK_BRIEF_%s" % suffix) + " " + tr(wanted))
				assert_false(brief.contains(tr(other)))


func test_flags_reach_chapter_seven_lines_and_the_teams_option_of_chapter_nine() -> void:
	for path in 2:
		for names in [&"public", &"private"]:
			var state: SagaProgress = _state(_profile(path), SEVEN)
			state.choices[&"names"] = names
			var summons: Array = _keys(state, _beat(state, SagaBeat.Kind.DIALOGUE).payload as EncounterData)
			assert_true(summons.has(SEVEN_LINES[path][0 if names == &"public" else 1]), "path %d names %s" % [path, names])
			assert_false(summons.has(SEVEN_LINES[path][1 if names == &"public" else 0]))
		for routes in [&"shared", &"sealed"]:
			for line in [&"joint", &"command"]:
				var state: SagaProgress = _state(_profile(path), NINE)
				state.choices[&"routes"] = routes
				state.choices[&"civil_line"] = line
				var choice: SagaChoice = _beat(state, SagaBeat.Kind.CHOICE).payload as SagaChoice
				var open: bool = routes == &"shared" and line == &"joint"
				assert_true(state.option_available(choice.find(&"faction")))
				assert_eq(state.option_available(choice.find(&"teams")), open, "path %d %s %s" % [path, routes, line])
				var talk: SagaBeat = state.chapter().beats(path).filter(func(beat: SagaBeat) -> bool: return beat.kind == SagaBeat.Kind.DIALOGUE)[0]
				var before: Array = _keys(state, talk.payload as EncounterData)
				var prefix: String = "SAGA_C9_BEFORE_FATE_%s" % ("A" if path == 0 else "E")
				assert_eq(before.has(prefix + "2"), open)
				assert_eq(before.has(prefix + "3"), routes == &"sealed")
				assert_eq(before.has(prefix + "4"), line == &"command")


func test_the_deck_is_cleared_by_every_story_style_and_both_paths() -> void:
	var runs: Array = []
	for style in StoryCampaign.CAMPAIGN.styles.size():
		runs.append([0, style, false])
	runs.append([1, 0, false])
	runs.append([1, 0, true])
	for spec in runs:
		var state: SagaProgress = _state(_profile(spec[0], spec[1], spec[2]), SEVEN)
		var mode: SideMode = SagaEmbeds.prepare(_beat(state, SagaBeat.Kind.SIDE), state.profile, state.space) as SideMode
		assert_true(mode.external)
		var run: Dictionary = SIDE_RUNNER.clear(mode, true, mode.data.boss_difficulty)
		var attempt: SideSimulation = run["sim"]
		print("saga c7 deck path %d style %d armed %s ticks=%d retries=%d" % [spec[0], spec[1], spec[2], run["ticks"], run["retries"]])
		assert_true(run["won"], "path %d style %d x=%.1f section=%d" % [spec[0], spec[1], attempt.player.x, attempt.section])


func test_the_last_defense_hunt_is_won_by_intents_on_both_paths() -> void:
	for path in 2:
		var won: bool = false
		for attempt in ATTEMPTS:
			var profile: StoryCampaign = _profile(path)
			for attribute in CHAPTER_SEVEN_POINTS:
				profile.attributes[attribute] += CHAPTER_SEVEN_POINTS[attribute]
			var state: SagaProgress = _state(profile, SEVEN)
			var duel: SagaDuel = SagaEmbeds.prepare(_beat(state, SagaBeat.Kind.HUNT), state.profile, state.space) as SagaDuel
			var hunt: HuntMode = duel.original as HuntMode
			assert_eq(hunt.hunt.id, HUNTS[path])
			var setup: DuelSetup = duel.build_setup()
			setup.rules.round_intro = false
			var sim: MatchSimulation = MatchSimulation.new(CONFIG, setup.rules, setup.characters, 91)
			sim.start_match()
			var runner: TickRunner = TickRunner.new()
			runner.start(sim, [AiController.new(HARD, setup.characters[0].ai_profile, 7 + attempt), HuntController.new(hunt.tracker, 11)])
			runner.objective = hunt.tracker
			for tick in HUNT_LIMIT:
				runner.step_once()
				if sim.match_winner != MatchSimulation.NO_WINNER:
					break
			won = sim.match_winner == 0 and hunt.tracker.condition_met()
			print("saga c7 hunt path %d attempt %d winner %d ticks %d condition %s" % [path, attempt + 1, sim.match_winner, sim.tick, hunt.tracker.condition_met()])
			if won:
				break
		assert_true(won, "path %d" % path)
