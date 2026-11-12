extends TestCase


func test_parry_challenge_keeps_the_consequences_of_the_duel() -> void:
	var rules: MatchRules = ParryChallengeMode.new().build_setup().rules
	assert_true(rules.exhaustion)
	assert_true(rules.wounds)
	assert_true(rules.blade_lock)
	assert_true(rules.finishers)


func test_parry_challenge_has_no_death_and_no_powers() -> void:
	var rules: MatchRules = ParryChallengeMode.new().build_setup().rules
	assert_true(rules.endless)
	assert_false(rules.endless_finishers, "no death means no finisher")
	assert_false(rules.powers)
