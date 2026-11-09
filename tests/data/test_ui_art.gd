extends TestCase

const CATALOG: PowerCatalog = preload("res://data/powers/catalog.tres")


func test_every_fighter_has_a_portrait() -> void:
	for id in CharacterRoster.IDS:
		var data: CharacterData = load(CharacterRoster.path(id)) as CharacterData
		assert_true(data.portrait != null, String(id))
		if data.variant != null:
			assert_true(data.variant.portrait != null, String(id) + " variant")


func test_every_power_has_a_small_icon_of_sixteen_pixels() -> void:
	for power in CATALOG.powers:
		assert_true(power.small_icon != null, String(power.id))
		assert_eq(power.small_icon.get_size(), Vector2(16, 16), String(power.id))
