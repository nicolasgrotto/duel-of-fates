extends TestCase

const PACED: Array[StringName] = [&"heron", &"reaper"]


func _raw(id: StringName) -> CharacterData:
	return CharacterRoster.source(id)


func _ticks(move: MoveData) -> Vector3i:
	return Vector3i(move.startup_ticks(), move.active_ticks(), move.recovery_ticks())


func test_only_the_acrobatic_style_has_a_cadence() -> void:
	for id in CharacterRoster.IDS + CharacterRoster.VARIANTS:
		var style: CombatStyleData = _raw(id).combat_style
		var paced: bool = style.cadence != null and not style.cadence.is_neutral()
		assert_eq(paced, style.id == &"acrobatic", String(id))


func test_acrobatic_moves_start_sooner_and_recover_later() -> void:
	for id in PACED:
		var raw: CharacterData = _raw(id)
		var data: CharacterData = CharacterRoster.character(id)
		for pair in [[raw.light_chain[0], data.light_chain[0]], [raw.heavy, data.heavy], [raw.forward_heavy, data.forward_heavy]]:
			var before: Vector3i = _ticks(pair[0])
			var after: Vector3i = _ticks(pair[1])
			assert_lt(after.x, before.x, "%s %s startup" % [id, pair[0].id])
			assert_eq(after.y, before.y, "%s %s active" % [id, pair[0].id])
			assert_gt(after.z, before.z, "%s %s recovery" % [id, pair[0].id])


func test_other_styles_keep_their_timings() -> void:
	for id in [&"guardian", &"shadow", &"bastion", &"mirror"]:
		var raw: CharacterData = _raw(id)
		var data: CharacterData = CharacterRoster.character(id)
		assert_eq(_ticks(data.heavy), _ticks(raw.heavy), String(id))
		assert_eq(_ticks(data.light_chain[0]), _ticks(raw.light_chain[0]), String(id))


func test_cadence_lands_on_whole_ticks_and_leaves_the_source_alone() -> void:
	var cadence: StyleCadence = StyleCadence.new()
	cadence.light = Vector3(0.85, 1.0, 1.25)
	var move: MoveData = _raw(&"heron").light_chain[0]
	var startup: float = move.startup
	var scaled: MoveData = cadence.scaled(move, false)
	assert_almost(scaled.startup * Ticks.RATE, float(scaled.startup_ticks()), 0.0001)
	assert_almost(move.startup, startup, 0.0)
	assert_eq(cadence.scaled(move, true), move, "a neutral heavy cadence returns the same move")


func test_the_duel_setup_does_not_pace_a_resolved_character_twice() -> void:
	var setup: DuelSetup = DuelSetup.new()
	var once: CharacterData = CharacterRoster.character(&"heron")
	setup.characters = [once, CharacterRoster.character(&"reaper")]
	setup.resolve_characters()
	assert_eq(_ticks(setup.characters[0].light_chain[0]), _ticks(once.light_chain[0]))
	assert_eq(_ticks(setup.characters[0].heavy), _ticks(once.heavy))
	assert_eq(_ticks(setup.characters[1].forward_heavy), _ticks(CharacterRoster.character(&"reaper").forward_heavy))
