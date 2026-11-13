extends TestCase

const TICKS: int = 1200


func test_same_duel_gives_same_text() -> void:
	var packed: PackedInt32Array = DuelFixture.random_intents(31, TICKS)
	var first: DuelFixture = DuelFixture.create(null, null, 4321)
	var second: DuelFixture = DuelFixture.create(null, null, 4321)
	first.play(packed, 0, TICKS)
	second.play(packed, 0, TICKS)
	var text: String = CanonicalState.of_match(first.sim)
	assert_eq(text, CanonicalState.of_match(second.sim))
	assert_eq(CanonicalState.diff(text, CanonicalState.of_match(second.sim)), "")
	assert_true(text.contains("\ntick = %d\n" % first.sim.tick))


func test_different_duels_give_readable_diff() -> void:
	var packed: PackedInt32Array = DuelFixture.random_intents(31, TICKS)
	var first: DuelFixture = DuelFixture.create(null, null, 4321)
	var second: DuelFixture = DuelFixture.create(null, null, 4321)
	first.play(packed, 0, TICKS)
	second.play(packed, 0, TICKS)
	second.fighter(1).health -= 1.0
	var report: String = CanonicalState.diff(CanonicalState.of_match(first.sim), CanonicalState.of_match(second.sim))
	assert_true(report.begins_with("1 differences"), report)
	assert_true(report.contains("fighters.1.health: expected "), report)


func test_resources_become_stable_ids() -> void:
	var fixture: DuelFixture = DuelFixture.versus(&"guardian", &"shadow")
	var power: PowerData = fixture.give_power(0, &"repulse")
	fixture.fighter(1).move = fixture.fighter(1).character.heavy
	var text: String = CanonicalState.of_match(fixture.sim)
	assert_true(text.contains("fighters.0.character = @CharacterData:guardian\n"), "character by id")
	assert_true(text.contains("fighters.1.move = @MoveData:%s\n" % fixture.fighter(1).move.id), "move by id")
	assert_true(text.contains("fighters.0.powers.0 = @%s\n" % power.resource_path), "other resources by path")
	assert_false(text.contains("Object#"), "no memory addresses")


func test_a_resource_writes_moves_by_value_even_when_they_have_a_file() -> void:
	var guardian: CharacterData = CharacterRoster.character(&"guardian")
	assert_false(guardian.counter.resource_path.is_empty())
	var text: String = CanonicalState.of_resource(guardian)
	assert_true(text.contains("counter.@type = \"MoveData\"\n"), "counter by value")
	assert_true(text.contains("counter.id = \"%s\"\n" % guardian.counter.id), "counter id")
	assert_false(text.contains("counter = @"), "counter not by reference")
	assert_true(text.contains("ai_profile = @%s\n" % guardian.ai_profile.resource_path), "other resources by path")


func test_unsaved_character_uses_its_id() -> void:
	var copy: CharacterData = DuelFixture.character(&"guardian").duplicate() as CharacterData
	assert_eq(copy.resource_path, "")
	assert_eq(CanonicalState.resource_id(copy), "CharacterData:guardian")


func test_values_are_written_in_fixed_text_with_sorted_keys() -> void:
	var text: String = CanonicalState.serialize({
		"b": 1.5, "a": [2, true], "c": {}, "d": Vector2(0.25, -3.0), "e": &"idle", "f": null, "g": PackedInt32Array(),
	})
	var expected: String = "a.0 = 2\na.1 = true\nb = 1.500000000\nc = {}\nd = (0.250000000, -3.000000000)\ne = \"idle\"\nf = null\ng = []\n"
	assert_eq(text, expected)


func test_digest_summarizes_equal_text() -> void:
	var fixture: DuelFixture = DuelFixture.create()
	var text: String = CanonicalState.of_match(fixture.sim)
	assert_eq(CanonicalState.digest(text), CanonicalState.digest(CanonicalState.of_match(fixture.sim)))
	assert_eq(CanonicalState.digest(text).length(), 64)


func test_state_hash_matches_within_one_process() -> void:
	var packed: PackedInt32Array = DuelFixture.random_intents(8, TICKS)
	var first: DuelFixture = DuelFixture.create(null, null, 99)
	var second: DuelFixture = DuelFixture.create(null, null, 99)
	first.play(packed, 0, TICKS)
	second.play(packed, 0, TICKS)
	assert_eq(first.sim.state_hash(), second.sim.state_hash())
