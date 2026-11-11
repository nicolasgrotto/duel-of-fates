extends TestCase


func test_resolved_characters_match_the_goldens() -> void:
	var texts: Dictionary = GoldenTables.characters()
	assert_eq(texts.size(), CharacterRoster.IDS.size() + GoldenTables.EXTRA_CHARACTERS.size() + StoryCampaign.CAMPAIGN.styles.size())
	for name in texts:
		var golden: String = GoldenTables.read(GoldenTables.character_path(name))
		assert_ne(golden, "", "missing golden for %s" % name)
		assert_eq(CanonicalState.diff(golden, texts[name]), "", name)


func test_protagonist_is_serialized_inline_by_its_id() -> void:
	var text: String = GoldenTables.characters()["protagonist_guardian"]
	assert_true(text.contains("\n@type = \"CharacterData\"\n") or text.begins_with("@type = \"CharacterData\"\n"))
	assert_true(text.contains("\nid = \"protagonist\"\n"))
	assert_true(text.contains("\nart.@type = \"FighterArt\"\n"), "the duplicated art has no file and is written inline")
