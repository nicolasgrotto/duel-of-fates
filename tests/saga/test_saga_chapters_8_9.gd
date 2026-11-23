extends TestCase

const CONFIG: CombatConfig = preload("res://data/balance/combat_config.tres")
const HARD: AiDifficultyData = preload("res://data/balance/ai/difficulty_hard.tres")
const BOSS: AiDifficultyData = preload("res://data/balance/ai/difficulty_boss.tres")
const SIDE_RUNNER = preload("res://tests/side/side_level_runner.gd")
const HUB_MODEL = preload("res://screens/saga/saga_hub_model.gd")
const SAVE_PATH: String = "user://test_saga_chapters_8_9.cfg"
const MISSION_LIMIT: int = 60000
const DUEL_LIMIT: int = 12000
const ATTEMPTS: int = 3
const HUNT_ATTEMPTS: int = 12
const RUN_DUEL_ATTEMPTS: int = 6
const EIGHT: int = 7
const NINE: int = 8
const CHAPTER_EIGHT: Array[SagaBeat.Kind] = [SagaBeat.Kind.DIALOGUE, SagaBeat.Kind.DUEL, SagaBeat.Kind.DIALOGUE]
const CHAPTER_NINE: Array[SagaBeat.Kind] = [SagaBeat.Kind.DUEL, SagaBeat.Kind.DIALOGUE, SagaBeat.Kind.CHOICE, SagaBeat.Kind.CUTSCENE]
const BOSSES: Array[Array] = [[&"sovereign", &"orbital_ring"], [&"elder", &"luminous_forest"]]
const FORETOLD: Array[StringName] = [&"foretold_eclipse", &"foretold"]
const ENDINGS: Dictionary = {[0, &"faction"]: &"ring_guard", [0, &"teams"]: &"ring_open", [1, &"faction"]: &"eclipse_seal", [1, &"teams"]: &"free_glade"}
const WITNESS: Dictionary = {&"ring_guard": 3, &"ring_open": 4, &"eclipse_seal": 3, &"free_glade": 4}
const BUILD: Array[StringName] = [&"health", &"blade", &"defense", &"vigor", &"agility"]
const PICKS: Dictionary = {&"routes": &"shared", &"names": &"public", &"civil_line": &"joint", &"fate": &"teams"}


class Router:
	var screen: StringName
	var params: Dictionary = {}

	func change(to: StringName, values: Dictionary = {}) -> void:
		screen = to
		params = values


var _router_busy: bool


func before_each() -> void:
	_router_busy = SceneRouter._busy
	SceneRouter._busy = true
	SagaMode.release()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)


func after_each() -> void:
	SagaMode.release()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	SceneRouter._busy = _router_busy


func _profile(path: int, armed: bool = false) -> StoryCampaign:
	var profile: StoryCampaign = StoryCampaign.create("Iria", path, 0, 0, 1, 1)
	if armed:
		var pistol: BlasterData = StoryCampaign.CAMPAIGN.blasters[0]
		profile.owned_blasters.append(pistol.id)
		profile.equip_blaster(pistol)
	return profile


func _spend(profile: StoryCampaign) -> void:
	var index: int = 0
	var stuck: int = 0
	while profile.free_points > 0 and stuck < BUILD.size():
		stuck = 0 if profile.raise(BUILD[index % BUILD.size()]) else stuck + 1
		index += 1


func _state(profile: StoryCampaign, chapter: int, path: String = "") -> SagaProgress:
	var state: SagaProgress = SagaProgress.new(SagaMode.campaign_data(), path)
	state.open_profile(profile)
	for index in chapter:
		profile.free_points += state.data.chapters[index].attribute_points[profile.difficulty]
	_spend(profile)
	state.chapter_index = chapter
	state.beat_index = 0
	return state


func _beat(state: SagaProgress, kind: SagaBeat.Kind) -> SagaBeat:
	for beat in state.chapter().beats(state.profile.path):
		if beat.kind == kind:
			return beat
	return null


func _fight(state: SagaProgress, beat: SagaBeat, label: String, attempts: int = ATTEMPTS) -> Dictionary:
	var ticks: int = 0
	for attempt in attempts:
		var duel: SagaDuel = SagaEmbeds.prepare(beat, state.profile, state.space) as SagaDuel
		var setup: DuelSetup = duel.build_setup()
		setup.rules.round_intro = false
		var sim: MatchSimulation = MatchSimulation.new(CONFIG, setup.rules, setup.characters, 61 + attempt)
		sim.start_match()
		var runner: TickRunner = TickRunner.new()
		var hunt: HuntMode = duel.original as HuntMode
		var rival: FighterController = HuntController.new(hunt.tracker, 11 + attempt) if hunt != null else duel.create_ai(setup.difficulty, setup.characters[1].ai_profile, 19 + attempt)
		runner.start(sim, [AiController.new(BOSS if hunt != null else HARD, setup.characters[0].ai_profile, 5 + attempt), rival])
		if hunt != null:
			runner.objective = hunt.tracker
		for tick in DUEL_LIMIT:
			runner.step_once()
			if sim.match_winner != MatchSimulation.NO_WINNER:
				break
		ticks += sim.tick
		var condition: bool = hunt == null or hunt.tracker.condition_met()
		var timed: bool = hunt == null or hunt.hunt.condition.goal == HuntCondition.Goal.TIME_LIMIT
		var won: bool = sim.match_winner == 0 and (condition or not timed)
		print("%s attempt %d winner %d ticks %d condition %s" % [label, attempt + 1, sim.match_winner, sim.tick, condition])
		if won:
			return {"won": true, "ticks": ticks, "condition": condition}
	return {"won": false, "ticks": ticks, "condition": false}


func _mission(state: SagaProgress, beat: SagaBeat) -> Dictionary:
	var prepared: RefCounted = SagaEmbeds.prepare(beat, state.profile, state.space)
	var sim: BlasterOpsSimulation = prepared.create_simulation()
	var enemies: BlasterOpsMissionController = BlasterOpsMissionController.new(sim.map, sim.targets.size())
	var allies: InfiltrationEscortController = InfiltrationEscortController.new(sim)
	var route: InfiltrationRoute = null if prepared is BlasterOpsMode else InfiltrationRoute.new(sim)
	var pilot: BlasterOpsMissionPilot = null if route != null else BlasterOpsMissionPilot.new(sim)
	var ticks: int = 0
	for tick in MISSION_LIMIT:
		sim.step(route.produce(sim) if route != null else pilot.produce(sim), enemies.produce_all(sim), allies.produce_all(sim))
		ticks = tick + 1
		if sim.mission.outcome != InfiltrationMissionState.Outcome.ACTIVE:
			break
	return {"won": sim.mission.outcome == InfiltrationMissionState.Outcome.COMPLETED, "ticks": ticks}


func _flight(state: SagaProgress, beat: SagaBeat) -> Dictionary:
	var flight: SpaceMode = SagaEmbeds.prepare(beat, state.profile, state.space) as SpaceMode
	var sim: SpaceSimulation = flight.create_simulation()
	var ai: SpaceEnemyController = SpaceEnemyController.new(sim.ships.size())
	var pilot: SpaceMissionPilot = SpaceMissionPilot.new()
	var ticks: int = 0
	for tick in Ticks.from_seconds(sim.mission.data.limit_seconds) + 1:
		sim.step(ai.produce_all(sim, pilot.produce(sim)))
		ticks = tick + 1
		if sim.mission.outcome != SpaceMissionState.Outcome.ACTIVE:
			break
	return {"won": sim.mission.outcome == SpaceMissionState.Outcome.COMPLETED, "ticks": ticks}


func _platforms(state: SagaProgress, beat: SagaBeat) -> Dictionary:
	var mode: SideMode = SagaEmbeds.prepare(beat, state.profile, state.space) as SideMode
	var run: Dictionary = SIDE_RUNNER.clear(mode, true, mode.data.boss_difficulty)
	return {"won": run["won"], "ticks": run["ticks"]}


func _play(state: SagaProgress, beat: SagaBeat, label: String) -> Dictionary:
	match beat.kind:
		SagaBeat.Kind.DUEL:
			return _fight(state, beat, label, RUN_DUEL_ATTEMPTS)
		SagaBeat.Kind.HUNT:
			return _fight(state, beat, label, HUNT_ATTEMPTS)
		SagaBeat.Kind.INFILTRATION, SagaBeat.Kind.INCURSION:
			return _mission(state, beat)
		SagaBeat.Kind.SPACE:
			return _flight(state, beat)
		SagaBeat.Kind.SIDE:
			return _platforms(state, beat)
	return {"won": true, "ticks": 0}


func _at_fate(path: int, flags: Dictionary) -> SagaProgress:
	var state: SagaProgress = _state(_profile(path), NINE, SAVE_PATH)
	for beat_id in flags:
		state.choices[beat_id] = flags[beat_id]
	while state.beat().kind != SagaBeat.Kind.CHOICE:
		assert_eq(state.advance(state.beat()), OK)
	return state


func test_chapters_eight_and_nine_follow_the_script_on_both_paths() -> void:
	var data: SagaData = SagaMode.campaign_data()
	assert_false(data.chapters[EIGHT].milestone)
	assert_false(data.chapters[NINE].milestone)
	for path in 2:
		var eighth: Array[SagaBeat] = data.chapters[EIGHT].beats(path)
		var ninth: Array[SagaBeat] = data.chapters[NINE].beats(path)
		assert_eq(eighth.size(), CHAPTER_EIGHT.size())
		assert_eq(ninth.size(), CHAPTER_NINE.size())
		for index in eighth.size():
			assert_eq(eighth[index].kind, CHAPTER_EIGHT[index], "chapter 8 beat %d" % index)
		for index in ninth.size():
			assert_eq(ninth[index].kind, CHAPTER_NINE[index], "chapter 9 beat %d" % index)
		var boss: EncounterData = eighth[1].payload
		assert_eq(boss.opponent, BOSSES[path][0])
		assert_eq(boss.arena.id, BOSSES[path][1])
		var foretold: EncounterData = ninth[0].payload
		assert_eq(foretold.opponent, FORETOLD[path])
		assert_eq(foretold.arena.id, &"flooded_sanctuary")
		assert_true(ninth[3].payload is SagaEndingSet)


func test_the_boss_and_foretold_duels_are_won_with_the_blade_and_with_a_blaster() -> void:
	for path in 2:
		for armed in [false, true]:
			for chapter in [EIGHT, NINE]:
				var state: SagaProgress = _state(_profile(path, armed), chapter)
				var beat: SagaBeat = _beat(state, SagaBeat.Kind.DUEL)
				var result: Dictionary = _fight(state, beat, "saga c%d %s path %d armed %s" % [chapter + 1, beat.id, path, armed])
				assert_true(result["won"], "chapter %d path %d armed %s" % [chapter + 1, path, armed])


func test_the_four_endings_play_from_the_choice_with_their_witness_line_and_close_the_saga() -> void:
	for key in ENDINGS:
		for names in [&"public", &"private"]:
			var state: SagaProgress = _at_fate(key[0], {&"routes": &"shared", &"civil_line": &"joint", &"names": names})
			var mode: SagaMode = SagaMode.new(state)
			var router: Router = Router.new()
			mode.navigate = router.change
			mode.choose(key[1])
			assert_eq(router.params.get("page"), SagaMode.Page.RESULT, "%s %s" % [key, names])
			assert_true(state.flags().has("c9_fate=%s" % key[1]))
			mode.launch()
			assert_eq(router.screen, &"ending")
			var ending: EndingData = router.params["ending"]
			var id: StringName = ENDINGS[key]
			assert_eq(ending.id, id)
			var witness: String = "SAGA_END_%s_%d" % [String(id).to_upper(), WITNESS[id] + (0 if names == &"public" else 1)]
			var other: String = "SAGA_END_%s_%d" % [String(id).to_upper(), WITNESS[id] + (1 if names == &"public" else 0)]
			assert_true(ending.lines.has(witness), "%s %s" % [id, names])
			assert_false(ending.lines.has(other))
			(router.params["leave"] as Callable).call()
			assert_true(state.has_finished())
			var saved: SagaProgress = SagaProgress.new(SagaMode.campaign_data(), SAVE_PATH)
			saved.read()
			assert_true(saved.has_finished(), "the end of the Saga is saved")
			assert_eq(saved.closing_option().id, key[1])
			assert_eq(HUB_MODEL.new(saved).ending_title(), tr("SAGA_END_%s_TITLE" % String(id).to_upper()))
			var epilogue: PackedStringArray = HUB_MODEL.new(saved).epilogue()
			assert_eq(epilogue.size(), 4, "routes, names, civil line and fate")
			SagaMode.release()


func test_the_teams_ending_is_locked_without_both_commitments() -> void:
	for path in 2:
		for flags in [{&"routes": &"sealed", &"civil_line": &"joint"}, {&"routes": &"shared", &"civil_line": &"command"}, {&"routes": &"sealed", &"civil_line": &"command"}]:
			var state: SagaProgress = _at_fate(path, flags)
			var mode: SagaMode = SagaMode.new(state)
			var router: Router = Router.new()
			mode.navigate = router.change
			var options: Array[Dictionary] = HUB_MODEL.new(state).options(state.beat())
			assert_false(options[1]["available"], "path %d %s" % [path, flags])
			assert_eq(options[1]["detail"], tr("SAGA_UI_REQUIRES"))
			mode.choose(&"teams")
			assert_eq(router.params.get("page"), SagaMode.Page.BRIEFING, "the locked option goes back to the briefing")
			assert_eq(state.beat().kind, SagaBeat.Kind.CHOICE)
			assert_false(state.choices.has(&"fate"))
			SagaMode.release()


func test_a_full_campaign_is_played_by_intents_on_each_path() -> void:
	for path in 2:
		var started: int = Time.get_ticks_msec()
		var state: SagaProgress = _state(_profile(path), 0)
		var ticks: int = 0
		var guard: int = 0
		var unmet: PackedStringArray = []
		while not state.has_finished() and guard < 60:
			guard += 1
			var beat: SagaBeat = state.beat()
			var label: String = "saga run path %d c%d %s" % [path, state.chapter().number, beat.id]
			var result: Dictionary = _play(state, beat, label)
			ticks += int(result["ticks"])
			assert_true(result["won"], label)
			if not result["won"]:
				return
			if not result.get("condition", true):
				unmet.append("c%d %s" % [state.chapter().number, beat.id])
			var pick: StringName = PICKS.get(beat.id, &"") if beat.kind == SagaBeat.Kind.CHOICE else &""
			var chapter: int = state.chapter_index
			assert_eq(state.advance(beat, pick), OK, label)
			if state.chapter_index != chapter:
				_spend(state.profile)
		assert_true(state.has_finished())
		assert_true(state.flags().has("c9_fate=teams"))
		print("saga run path %d beats=%d simulated_ticks=%d (%.1f min of play) wall=%.1f s hunt conditions not met by the pilot: %s" % [path, guard, ticks, ticks / 3600.0, (Time.get_ticks_msec() - started) / 1000.0, unmet])
