extends TestCase

const SOLVER_PATH: String = "res://presentation/fighters/pose_solver.gd"
const GRIP_BRANCHES: PackedStringArray = ["WeaponData.Kind", "weapon.kind", "weapon.hands", "_holds_two_blades", "WeaponPoseProfile"]


func test_every_character_gets_the_strategy_of_its_weapon_profile() -> void:
	for id in CharacterRoster.IDS + CharacterRoster.VARIANTS:
		var weapon: WeaponData = CharacterRoster.character(id).weapon
		var strategy: WeaponPoseStrategy = WeaponPoseStrategies.for_weapon(weapon)
		var haft: bool = weapon.kind == WeaponData.Kind.STAFF or weapon.kind == WeaponData.Kind.LANCE
		assert_eq(strategy.profile, WeaponPoseProfile.for_weapon(weapon), String(id))
		assert_eq(strategy.holds_two_blades(), weapon.kind == WeaponData.Kind.DUAL, String(id))
		assert_eq(strategy.fits_guard_grip(), not haft, String(id))


func test_the_solver_chooses_the_grip_only_once() -> void:
	var source: String = FileAccess.get_file_as_string(SOLVER_PATH)
	for branch in GRIP_BRANCHES:
		assert_eq(source.count(branch), 0, branch)
	assert_eq(source.count("WeaponPoseStrategies.for_weapon"), 1)
