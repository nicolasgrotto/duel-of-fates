extends TestCase

const TEXEL_TOLERANCE: float = 1.0
const SOURCE_HILT_TEXELS: Dictionary = {
	&"guardian": 16.1,
	&"corsair": 6.4,
	&"lynx": 6.9,
	&"holster": 10.3,
	&"bastion": 12.6,
	&"forge": 8.1,
	&"awakened_shadow": 8.6,
	&"wasp": 7.2,
	&"ember": 10.1,
	&"reaper": 35.7,
	&"lance": 55.4,
}
const ONE_HAND_BEHIND: float = 0.35


func test_hilts_follow_the_reduced_source_length() -> void:
	for id in SOURCE_HILT_TEXELS:
		var data: CharacterData = CharacterRoster.character(id)
		var texels: float = data.weapon.hilt_length * data.art.pixels_per_unit
		assert_true(absf(texels - SOURCE_HILT_TEXELS[id]) <= TEXEL_TOLERANCE, "%s hilt %.1f texels, source %.1f" % [id, texels, SOURCE_HILT_TEXELS[id]])


func test_one_handed_grips_sit_near_the_emitter() -> void:
	assert_almost(WeaponPoseProfile.for_key("single_1h").hilt_behind, ONE_HAND_BEHIND)


func test_the_hilt_spans_the_grip_point() -> void:
	for id in SOURCE_HILT_TEXELS:
		var data: CharacterData = CharacterRoster.character(id)
		var pose: RigPose = RigPose.new()
		var geometry: WeaponPose = WeaponPose.new()
		geometry.compute(data.weapon, pose)
		var along: float = (pose.grip - geometry.hilt_from).dot(geometry.blade_direction)
		assert_true(along > 0.0 and along < data.weapon.hilt_length, "%s grip inside the hilt" % id)
		assert_almost(geometry.hilt_from.distance_to(geometry.hilt_to), data.weapon.hilt_length)
