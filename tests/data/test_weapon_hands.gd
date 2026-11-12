extends TestCase

const CHARACTERS_FOLDER: String = "res://data/characters"
const CHARACTER_COUNT: int = 19
const TWO_HANDED_WEAPONS: Array[int] = [WeaponData.Kind.DUAL, WeaponData.Kind.LANCE, WeaponData.Kind.STAFF]


static func family_hands(data: CharacterData) -> int:
	if TWO_HANDED_WEAPONS.has(data.weapon.kind):
		return 2
	return 1 if data.family.grip == MotionFamily.Grip.ONE_HANDED else 2


func _every_character() -> Array[CharacterData]:
	var found: Array[CharacterData] = []
	for folder in DirAccess.get_directories_at(CHARACTERS_FOLDER):
		var path: String = "%s/%s/%s.tres" % [CHARACTERS_FOLDER, folder, folder]
		if ResourceLoader.exists(path):
			found.append(load(path) as CharacterData)
	return found


func test_weapon_hands_match_family_grip() -> void:
	var characters: Array[CharacterData] = _every_character()
	assert_eq(characters.size(), CHARACTER_COUNT)
	for data in characters:
		assert_eq(data.weapon.hands, family_hands(data), "%s grip hands" % data.id)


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
		var source: CharacterData = CharacterRoster.character(StoryCampaign.CAMPAIGN.styles[style])
		assert_eq(campaign.protagonist().weapon.hands, source.weapon.hands, "style %s" % StoryCampaign.CAMPAIGN.styles[style])
