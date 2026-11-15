extends TestCase

const KEYS: PackedStringArray = ["single_1h", "single_2h", "dual", "lance", "staff"]


func test_every_class_and_hand_count_has_a_profile_file() -> void:
	for key in KEYS:
		assert_true(ResourceLoader.exists(WeaponPoseProfile.PATH % key), "profile %s" % key)
		var profile: WeaponPoseProfile = WeaponPoseProfile.for_key(key)
		assert_eq(String(profile.id), key)


func test_every_character_weapon_reads_a_matching_profile() -> void:
	for id in CharacterRoster.IDS + [&"awakened_shadow", &"holster", &"foretold_eclipse"]:
		var data: CharacterData = CharacterRoster.character(id)
		var profile: WeaponPoseProfile = WeaponPoseProfile.for_weapon(data.weapon)
		assert_true(profile != null, "%s has a weapon pose profile" % id)
		assert_eq(profile.kind, data.weapon.kind, String(id))
		if data.weapon.kind == WeaponData.Kind.SINGLE:
			assert_eq(profile.hands, data.weapon.hands, String(id))
			if data.weapon.hands >= 2:
				assert_true(profile.holds_back_hand(data.family.back_hand_spacing), "%s family places the back hand inside the profile range" % id)


func test_the_profiles_keep_the_current_hilt_and_hand_values() -> void:
	assert_almost(WeaponPoseProfile.for_key("single_1h").hilt_behind, 0.35)
	assert_almost(WeaponPoseProfile.for_key("single_2h").hilt_behind, 0.5)
	assert_almost(WeaponPoseProfile.for_key("lance").hilt_behind, 0.6)
	assert_almost(WeaponPoseProfile.for_key("staff").hilt_behind, 0.65)
	assert_almost(WeaponPoseProfile.dual().second_hilt, 10.0)
	assert_almost(WeaponPoseProfile.for_key("lance").hand_spacing, 22.0)
	assert_almost(WeaponPoseProfile.for_key("staff").hand_spacing, 14.0)


func test_a_missing_profile_is_reported() -> void:
	assert_false(ResourceLoader.exists(WeaponPoseProfile.PATH % "single_3h"))
