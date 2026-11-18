extends TestCase

const FROZEN_ORDER: Array[StringName] = [&"technique", &"fury", &"flight", &"holster"]
const FROZEN_CHARACTERS: Array[StringName] = [&"guardian", &"shadow", &"heron", &"holster"]
const FROZEN_KEYS: PackedStringArray = ["STYLE_TECHNIQUE", "STYLE_FURY", "STYLE_FLIGHT", "STYLE_HOLSTER"]
const STORY_CODE: String = "res://core/story_campaign.gd"


func test_the_order_of_the_four_styles_is_frozen() -> void:
	var styles: Array[StoryStyleData] = StoryCampaign.CAMPAIGN.styles
	assert_true(styles.size() >= FROZEN_ORDER.size())
	for index in FROZEN_ORDER.size():
		assert_eq(styles[index].id, FROZEN_ORDER[index], "style %d" % index)
		assert_eq(styles[index].character.id, FROZEN_CHARACTERS[index], "style %d" % index)
		assert_eq(styles[index].name_key, FROZEN_KEYS[index], "style %d" % index)


func test_an_old_save_opens_with_the_same_style() -> void:
	for index in FROZEN_ORDER.size():
		var campaign: StoryCampaign = StoryCampaign.from_dict({"name": "Iria", "path": 0, "style": index, "look": 0})
		assert_eq(campaign.style, index)
		assert_eq(campaign.to_dict()["style"], index)
		assert_eq(campaign.style_data().id, FROZEN_ORDER[index])
	assert_eq(StoryCampaign.from_dict({"name": "Iria", "style": 99}).style, StoryCampaign.CAMPAIGN.styles.size() - 1)
	assert_eq(StoryCampaign.from_dict({"name": "Iria"}).style, 0)


func test_the_style_fills_the_empty_technique_slots_of_its_character() -> void:
	var technique: CharacterData = StoryCampaign.CAMPAIGN.styles[0].base_character()
	assert_eq(technique.technique_air, StoryCampaign.CAMPAIGN.styles[0].technique_air)
	var flight: CharacterData = StoryCampaign.CAMPAIGN.styles[2].base_character()
	assert_eq(flight.technique_forward, StoryCampaign.CAMPAIGN.styles[2].technique_forward)
	assert_true(StoryCampaign.CAMPAIGN.styles[0].character.technique_air == null)
	assert_true(StoryCampaign.CAMPAIGN.styles[2].character.technique_forward == null)


func test_a_style_without_overrides_keeps_its_character() -> void:
	var fury: StoryStyleData = StoryCampaign.CAMPAIGN.styles[1]
	assert_true(is_same(fury.base_character(), fury.character))


func test_typed_overrides_replace_the_character_fields_without_touching_it() -> void:
	var guardian: CharacterData = DuelFixture.character(&"guardian")
	var lance: CharacterData = DuelFixture.character(&"lance")
	var style: StoryStyleData = StoryStyleData.new()
	style.character = StoryCampaign.CAMPAIGN.styles[0].character
	style.weapon = lance.weapon
	style.family = lance.family
	style.body_art = lance.art
	style.combat_style = lance.combat_style
	var resolved: CharacterData = style.base_character()
	assert_eq(resolved.weapon, lance.weapon)
	assert_eq(resolved.family, lance.family)
	assert_eq(resolved.art, lance.art)
	assert_eq(resolved.combat_style, lance.combat_style)
	assert_eq(style.character.weapon.hands, guardian.weapon.hands)
	assert_ne(style.character.family, lance.family)


func test_only_the_holster_style_draws_a_blaster_and_it_starts_with_one() -> void:
	for style in StoryCampaign.CAMPAIGN.styles:
		assert_eq(style.uses_blaster, style.id == &"holster", String(style.id))
		assert_eq(style.starting_blaster != null, style.uses_blaster, String(style.id))
	var holster: StoryCampaign = StoryCampaign.create("Iria", 0, 3, 0, 0, 1)
	assert_eq(holster.blaster_id, StoryCampaign.CAMPAIGN.styles[3].starting_blaster.id)
	assert_eq(holster.owned_blasters, [holster.blaster_id])


func test_the_holster_blade_kit_comes_from_the_style_data() -> void:
	var holster: StoryStyleData = StoryCampaign.CAMPAIGN.styles[3]
	var kit: CharacterData = holster.base_character()
	assert_eq(kit.technique_forward, holster.ability_source.technique_forward)
	assert_eq(kit.technique_back, holster.ability_source.technique_back)
	assert_true(is_same(kit.ability, holster.ability_source.ability))
	assert_eq(kit.ability_key, holster.ability_source.ability_key)
	assert_eq(kit.technique_air, holster.character.technique_air)


func test_the_story_code_names_no_character() -> void:
	var source: String = FileAccess.get_file_as_string(STORY_CODE)
	assert_ne(source, "")
	for id in CharacterRoster.IDS + GoldenTables.EXTRA_CHARACTERS:
		assert_false(source.contains("\"%s\"" % id), "%s names %s" % [STORY_CODE, id])


func test_the_pair_style_comes_fifth_with_two_blades_and_the_wasp_kit() -> void:
	var styles: Array[StoryStyleData] = StoryCampaign.CAMPAIGN.styles
	assert_eq(styles[4].id, &"pair")
	assert_eq(styles[4].name_key, "STYLE_PAIR")
	var pair: CharacterData = styles[4].base_character()
	assert_eq(pair.weapon.kind, WeaponData.Kind.DUAL)
	assert_eq(pair.family.id, &"wasp")
	assert_eq(pair.finisher_pool.id, &"wasp")
	assert_eq(pair.combat_style, DuelFixture.character(&"shadow").combat_style, "the aggressive style")
	assert_true(pair.technique_forward != null and pair.technique_back != null and pair.technique_air != null, "five useful nodes in the blade tree")
	var campaign: StoryCampaign = StoryCampaign.create("Iria", 0, 4, 0, 0, 1)
	assert_eq(campaign.to_dict()["style"], 4)
	assert_eq(StoryCampaign.from_dict(campaign.to_dict()).style_data().id, &"pair")
	var hero: CharacterData = campaign.protagonist()
	assert_eq(hero.weapon.kind, WeaponData.Kind.DUAL)
	assert_true(hero.light_chain[hero.light_chain.size() - 1].pose_track != null, "the chain closes on the scissors")


func test_the_colossus_style_comes_sixth_with_the_broad_blade_and_its_armour() -> void:
	var styles: Array[StoryStyleData] = StoryCampaign.CAMPAIGN.styles
	assert_eq(styles[5].id, &"colossus")
	assert_eq(styles[5].name_key, "STYLE_COLOSSUS")
	var colossus: CharacterData = styles[5].base_character()
	assert_eq(colossus.weapon.hands, 2)
	assert_gt(colossus.weapon.blade_width, 1.0, "a broad blade")
	assert_eq(colossus.family.id, &"colossus")
	assert_eq(colossus.finisher_pool.id, &"colossus")
	assert_eq(colossus.combat_style, DuelFixture.character(&"bastion").combat_style, "the heavy style")
	assert_gt(colossus.ability.move.armor_hits, 0, "the strike carries armour")
	assert_true(colossus.technique_forward != null and colossus.technique_back != null and colossus.technique_air != null)
	var campaign: StoryCampaign = StoryCampaign.create("Oren", 1, 5, 0, 0, 1)
	assert_eq(StoryCampaign.from_dict(campaign.to_dict()).style_data().id, &"colossus")
	assert_eq(campaign.protagonist().weapon.hands, 2)
