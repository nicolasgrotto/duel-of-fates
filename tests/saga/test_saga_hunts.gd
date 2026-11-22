extends TestCase

const CONFIG: CombatConfig = preload("res://data/balance/combat_config.tres")
const HARD: AiDifficultyData = preload("res://data/balance/ai/difficulty_hard.tres")
const EMBER: HuntData = preload("res://data/saga/hunts/ember_gate.tres")
const HERON: HuntData = preload("res://data/saga/hunts/heron_gate.tres")
const ARENAS: Dictionary = {&"ember_gate": &"orbital_ring", &"heron_gate": &"luminous_forest"}
const STYLES: Array[int] = [0, 4]
const LIMIT: int = 12000
const ATTEMPTS: int = 3
const CHAPTER_SEVEN_POINTS: Dictionary = {&"health": 3, &"blade": 3, &"defense": 3, &"vigor": 2, &"agility": 2}


func _runner(hunt: HuntData, style: int = 0, path: int = 0, scripted: bool = true, attempt: int = 0) -> TickRunner:
	var profile: StoryCampaign = StoryCampaign.create("Iria", path, style, 0, 1, 1)
	for attribute in CHAPTER_SEVEN_POINTS:
		profile.attributes[attribute] += CHAPTER_SEVEN_POINTS[attribute]
	var duel: SagaDuel = SagaDuel.new(HuntMode.new(hunt), profile)
	var setup: DuelSetup = duel.build_setup()
	setup.rules.round_intro = false
	var sim: MatchSimulation = MatchSimulation.new(CONFIG, setup.rules, setup.characters, 91)
	sim.start_match()
	var tracker: HuntTracker = (duel.original as HuntMode).tracker
	var runner: TickRunner = TickRunner.new()
	if scripted:
		runner.start(sim, [ChoreographyController.new(ExhibitionBout.new(), 0), ChoreographyController.new(ExhibitionBout.new(), 1)])
	else:
		runner.start(sim, [AiController.new(HARD, setup.characters[0].ai_profile, 7 + attempt), HuntController.new(tracker, 11)])
	runner.objective = tracker
	runner.step_once()
	return runner


func test_saga_hunts_are_complete_and_stay_out_of_the_menu() -> void:
	for hunt in [EMBER, HERON]:
		assert_false(HuntMode.HUNTS.has(hunt), String(hunt.id))
		assert_eq(hunt.arena.id, ARENAS[hunt.id])
		assert_eq(hunt.phases.size(), 3)
		assert_true(hunt.condition != null)
		assert_false(hunt.before.is_empty())
		assert_false(hunt.after.is_empty())
		var previous: float = 2.0
		for phase in hunt.phases:
			assert_lt(phase.health_threshold, previous)
			previous = phase.health_threshold
			assert_eq(phase.powers.size(), 3)
			for power in phase.powers:
				assert_true(phase.flow_level >= power.min_level, String(power.id))


func test_phases_switch_at_their_thresholds_with_their_powers() -> void:
	for hunt in [EMBER, HERON]:
		var runner: TickRunner = _runner(hunt)
		var tracker: HuntTracker = runner.objective as HuntTracker
		var boss: FighterState = runner.sim.fighters[1]
		assert_eq(tracker.phase_index, 0)
		boss.health = boss.max_health * hunt.phases[1].health_threshold
		runner.step_once()
		assert_eq(tracker.phase_index, 1)
		assert_eq(boss.powers[0], hunt.phases[1].powers[0])
		boss.health = boss.max_health * hunt.phases[2].health_threshold
		runner.step_once()
		assert_eq(tracker.phase_index, 2)
		assert_eq(boss.powers[0], hunt.phases[2].powers[0])


func test_conditions_pass_and_fail() -> void:
	var timed: TickRunner = _runner(EMBER)
	var clock: HuntTracker = timed.objective as HuntTracker
	assert_true(clock.condition_met(), "inside the time limit")
	clock.fight_ticks = Ticks.from_seconds(EMBER.condition.seconds) + 1
	assert_false(clock.condition_met(), "the gate closed")
	var dance: TickRunner = _runner(HERON)
	var song: HuntTracker = dance.objective as HuntTracker
	assert_true(song.condition_met())
	song.fight_ticks = Ticks.from_seconds(HERON.condition.seconds) + 1
	assert_false(song.condition_met(), "the dance ended")


func test_both_hunts_can_be_won_by_intents_with_two_styles_on_both_paths() -> void:
	for hunt in [EMBER, HERON]:
		for style in STYLES:
			for path in [0, 1]:
				var won: bool = false
				for attempt in ATTEMPTS:
					var runner: TickRunner = _runner(hunt, style, path, false, attempt)
					var tracker: HuntTracker = runner.objective as HuntTracker
					for tick in LIMIT:
						runner.step_once()
						if runner.sim.match_winner != MatchSimulation.NO_WINNER:
							break
					won = runner.sim.match_winner == 0 and tracker.condition_met()
					print("saga hunt %s style %d path %d attempt %d winner %d ticks %d phase %d condition %s" % [hunt.id, style, path, attempt + 1, runner.sim.match_winner, runner.sim.tick, tracker.phase_index, tracker.condition_met()])
					if won:
						break
				assert_true(won, "%s style %d path %d" % [hunt.id, style, path])
