extends TestCase

const TICKS: int = 3000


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
