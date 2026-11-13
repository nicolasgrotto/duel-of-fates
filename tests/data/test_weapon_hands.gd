extends TestCase

const CHARACTERS_FOLDER: String = "res://data/characters"
const CHARACTER_COUNT: int = 19
const TWO_HANDED_WEAPONS: Array[int] = [WeaponData.Kind.DUAL, WeaponData.Kind.LANCE, WeaponData.Kind.STAFF]
const ONE_HANDED: Array[StringName] = [&"mirror", &"sovereign", &"echo", &"corsair", &"lynx"]


func _every_character() -> Array[CharacterData]:
	var found: Array[CharacterData] = []
	for folder in DirAccess.get_directories_at(CHARACTERS_FOLDER):
		var path: String = "%s/%s/%s.tres" % [CHARACTERS_FOLDER, folder, folder]
		if ResourceLoader.exists(path):
			found.append(load(path) as CharacterData)
	return found


func test_weapon_hands_keep_the_grips_the_families_gave() -> void:
	var characters: Array[CharacterData] = _every_character()
	assert_eq(characters.size(), CHARACTER_COUNT)
	for data in characters:
		var expected: int = 1 if ONE_HANDED.has(data.id) else 2
		assert_eq(data.weapon.hands, expected, "%s hands" % data.id)
		if expected == 1:
			assert_false(TWO_HANDED_WEAPONS.has(data.weapon.kind), "%s one hand on a two-handed weapon" % data.id)


func test_every_character_file_writes_its_hands() -> void:
	for folder in DirAccess.get_directories_at(CHARACTERS_FOLDER):
		var path: String = "%s/%s/%s.tres" % [CHARACTERS_FOLDER, folder, folder]
		if ResourceLoader.exists(path):
			assert_true(FileAccess.get_file_as_string(path).contains("\nhands = "), "%s states hands explicitly" % folder)


func test_ember_and_lance_hold_with_two_hands() -> void:
	assert_eq(CharacterRoster.character(&"ember").weapon.hands, 2, "dual blades on a one-handed family")
	assert_eq(CharacterRoster.character(&"lance").weapon.hands, 2, "a lance on a one-handed family")
	assert_eq(CharacterRoster.character(&"mirror").weapon.hands, 1)


func test_protagonist_inherits_the_hands_of_the_style() -> void:
	for style in StoryCampaign.CAMPAIGN.styles.size():
		var campaign: StoryCampaign = StoryCampaign.create("Teste", 0, style, 0, 0, 1)
		var source: CharacterData = CharacterRoster.character(StoryCampaign.CAMPAIGN.styles[style].character.id)
		assert_eq(campaign.protagonist().weapon.hands, source.weapon.hands, "style %s" % StoryCampaign.CAMPAIGN.styles[style].id)
