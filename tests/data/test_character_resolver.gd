extends TestCase

const AI_SLOTS: Array[StringName] = [&"light_chain", &"heavy", &"forward_heavy", &"shove", &"technique_forward", &"technique_back", &"technique_air", &"ability", &"can_feint", &"ai_profile"]


func _every_character() -> Array[CharacterData]:
	var found: Array[CharacterData] = []
	for id in CharacterRoster.IDS + CharacterRoster.VARIANTS:
		found.append(CharacterRoster.source(id))
	found.append(CharacterRoster.source(&"holster"))
	return found


func test_a_character_without_a_style_resolves_to_itself() -> void:
	for character in _every_character():
		var copy: CharacterData = character.duplicate() as CharacterData
		copy.combat_style = null
		assert_true(is_same(CharacterResolver.resolve(copy), copy), String(character.id))
	assert_true(CharacterResolver.resolve(null) == null)


func test_a_character_the_style_fills_nothing_resolves_to_itself() -> void:
	for character in _every_character():
		if not character.combat_style.fills(character):
			assert_true(is_same(CharacterResolver.resolve(character), character), String(character.id))


func test_resolution_never_changes_the_source_resource() -> void:
	for character in _every_character():
		var before: String = CanonicalState.of_resource(character)
		CharacterResolver.resolve(character)
		assert_eq(CanonicalState.of_resource(character), before, String(character.id))


func test_resolving_twice_gives_the_same_character() -> void:
	for character in _every_character():
		var once: CharacterData = CharacterResolver.resolve(character)
		assert_eq(CanonicalState.of_resource(CharacterResolver.resolve(once)), CanonicalState.of_resource(once), String(character.id))


func test_the_ai_reads_the_same_slots_after_resolution() -> void:
	for character in _every_character():
		var resolved: CharacterData = CharacterResolver.resolve(character)
		for slot in AI_SLOTS:
			var expected: Variant = character.get(slot)
			if StyleMoves.SLOTS.has(slot) and StyleMoves.is_unset(expected):
				expected = character.combat_style.get(slot)
			assert_true(is_same(resolved.get(slot), expected) or resolved.get(slot) == expected, "%s %s" % [character.id, slot])
			assert_false(StyleMoves.SLOTS.has(slot) and StyleMoves.is_unset(resolved.get(slot)), "%s %s empty" % [character.id, slot])


func test_duel_mode_hands_out_the_resolved_character() -> void:
	for id in CharacterRoster.IDS:
		var expected: String = CanonicalState.of_resource(CharacterResolver.resolve(CharacterRoster.character(id)))
		assert_eq(CanonicalState.of_resource(DuelMode.character(id)), expected, String(id))


func test_the_duel_setup_resolves_every_slot_once_before_the_match() -> void:
	var setup: DuelSetup = DuelSetup.new()
	setup.characters = [CharacterRoster.character(&"guardian"), CharacterRoster.character(&"wasp")]
	setup.resolve_characters()
	assert_eq(setup.characters.size(), 2)
	assert_eq(setup.characters[0].id, &"guardian")
	assert_eq(setup.characters[1].id, &"wasp")


func test_the_protagonist_starts_from_the_resolved_style_character() -> void:
	for style in StoryCampaign.CAMPAIGN.styles.size():
		var campaign: StoryCampaign = StoryCampaign.create("Teste", 0, style, 0, 0, 1)
		var source: CharacterData = CharacterResolver.resolve(campaign.style_character())
		var hero: CharacterData = campaign.protagonist()
		assert_true(is_same(hero.heavy, source.heavy), "style %d" % style)
		assert_true(is_same(hero.light_chain, source.light_chain) or hero.light_chain == source.light_chain, "style %d" % style)
