extends TestCase

const FROZEN_ORDER: Array[StringName] = [&"technique", &"fury", &"flight", &"holster"]
const FROZEN_CHARACTERS: Array[StringName] = [&"guardian", &"shadow", &"heron", &"holster"]


func test_the_order_of_the_four_styles_is_frozen() -> void:
	var styles: Array[StoryStyleData] = StoryCampaign.CAMPAIGN.styles
	assert_true(styles.size() >= FROZEN_ORDER.size())
	for index in FROZEN_ORDER.size():
		assert_eq(styles[index].id, FROZEN_ORDER[index], "style %d" % index)
		assert_eq(styles[index].character.id, FROZEN_CHARACTERS[index], "style %d" % index)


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
