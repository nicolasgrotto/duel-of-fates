extends TestCase

const TICKS: int = 3000
const PAIR_TICKS: int = 900
const REPLAY_TICKS: int = 600
const MID_EVENT_TICKS: int = 10


func test_same_seed_and_intents_give_same_state() -> void:
	var packed: PackedInt32Array = DuelFixture.random_intents(99, TICKS)
	var first: DuelFixture = DuelFixture.create(null, null, 1234)
	var second: DuelFixture = DuelFixture.create(null, null, 1234)
	first.play(packed, 0, TICKS)
	second.play(packed, 0, TICKS)
	assert_eq(first.sim.capture(), second.sim.capture())
	assert_gt(first.sim.tick, 0)


func test_restored_snapshot_replays_identically() -> void:
	var packed: PackedInt32Array = DuelFixture.random_intents(5, TICKS)
	var original: DuelFixture = DuelFixture.create(null, null, 77)
	original.play(packed, 0, TICKS >> 1)
	var snapshot: Dictionary = original.sim.capture()
	original.play(packed, TICKS >> 1, TICKS)
	var replay: DuelFixture = DuelFixture.create(null, null, 1)
	replay.sim.restore(snapshot)
	replay.play(packed, TICKS >> 1, TICKS)
	assert_eq(replay.sim.capture(), original.sim.capture())


func test_intent_packing_round_trips() -> void:
	var intent: Intent = Intent.new()
	intent.move_x = -1
	intent.press(Intent.Command.HEAVY)
	intent.hold(Intent.Command.BLOCK)
	var copy: Intent = Intent.new()
	copy.unpack(intent.pack())
	assert_eq(copy.move_x, -1)
	assert_eq(copy.pressed, intent.pressed)
	assert_eq(copy.held, intent.held)
	copy.unpack_relative(intent.pack_relative(-1), 1)
	assert_eq(copy.move_x, 1, "relative packing mirrors the direction")


func test_every_roster_pair_is_deterministic_on_both_sides() -> void:
	var packed: PackedInt32Array = DuelFixture.random_intents(23, PAIR_TICKS)
	var diverged: PackedStringArray = []
	var loaded: Dictionary = {}
	for id in CharacterRoster.IDS:
		loaded[id] = CharacterRoster.character(id)
	for first in CharacterRoster.IDS:
		for second in CharacterRoster.IDS:
			var report: String = _pair_divergence([loaded[first], loaded[second]], packed)
			if report != "":
				diverged.append("%s x %s: %s" % [first, second, report])
	assert_true(diverged.is_empty(), "\n".join(diverged.slice(0, 3)))


func test_snapshot_mid_finisher_replays_identically() -> void:
	var rules: MatchRules = MatchRules.new()
	rules.rounds_to_win = 1
	rules.fixed_finishers = true
	var cast: Array[CharacterData] = [CharacterRoster.character(&"guardian"), CharacterRoster.character(&"shadow")]
	var duel: DuelFixture = DuelFixture.create(rules, null, 7, cast)
	duel.skip_intro()
	duel.place(200.0)
	duel.fighter(1).health = 1.0
	duel.intents[0].move_x = duel.fighter(0).facing
	duel.press(0, Intent.Command.SPECIAL)
	duel.step_until(func() -> bool: return duel.count_events(CombatEvent.Type.DEATH) > 0, 60)
	duel.step(MID_EVENT_TICKS)
	assert_true(duel.sim.cinematic_ko and duel.sim.phase == MatchSimulation.Phase.KO, "snapshot inside the finisher")
	_assert_replays(duel, DuelFixture.create(rules, null, 1, cast), "finisher")


func test_snapshot_mid_blade_lock_replays_identically() -> void:
	var duel: DuelFixture = DuelFixture.create()
	duel.skip_intro()
	duel.place(50.0)
	duel.press(0, Intent.Command.HEAVY)
	duel.press(1, Intent.Command.HEAVY)
	duel.step_until(func() -> bool: return BladeLockResolver.is_active(duel.sim), 40)
	duel.step(MID_EVENT_TICKS)
	assert_true(BladeLockResolver.is_active(duel.sim), "snapshot inside the blade lock")
	_assert_replays(duel, DuelFixture.create(), "blade lock")


func test_snapshot_mid_singularity_replays_identically() -> void:
	var duel: DuelFixture = DuelFixture.versus(&"sovereign", &"guardian")
	duel.place(440.0)
	duel.set_level(0, 7)
	duel.set_level(1, 7)
	duel.give_power(0, &"singularity")
	duel.cast(0)
	duel.step_until(func() -> bool: return duel.fighter(0).singularity_ticks > 0, 60)
	duel.step(MID_EVENT_TICKS * 6)
	assert_gt(duel.fighter(0).singularity_ticks, 0, "snapshot inside the Singularity")
	var cast: Array[CharacterData] = [CharacterRoster.character(&"sovereign"), CharacterRoster.character(&"guardian")]
	_assert_replays(duel, DuelFixture.create(null, null, 1, cast), "singularity")


func _pair_divergence(cast: Array[CharacterData], packed: PackedInt32Array) -> String:
	var runs: Array[String] = []
	for run in 2:
		var duel: DuelFixture = DuelFixture.create(null, null, 1234, cast)
		duel.skip_intro()
		duel.play(packed, 0, PAIR_TICKS)
		runs.append(CanonicalState.of_match(duel.sim))
	return CanonicalState.diff(runs[0], runs[1], 3)


func _assert_replays(original: DuelFixture, replay: DuelFixture, label: String) -> void:
	var packed: PackedInt32Array = DuelFixture.random_intents(41, REPLAY_TICKS)
	replay.sim.restore(original.sim.capture())
	original.play(packed, 0, REPLAY_TICKS)
	replay.play(packed, 0, REPLAY_TICKS)
	var report: String = CanonicalState.diff(CanonicalState.of_match(original.sim), CanonicalState.of_match(replay.sim))
	assert_eq(report, "", label)
