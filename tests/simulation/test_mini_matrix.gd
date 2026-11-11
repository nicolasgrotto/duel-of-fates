extends TestCase


func test_mini_matrix_matches_the_golden() -> void:
	var golden: String = GoldenTables.read(GoldenTables.MINI_MATRIX_PATH)
	assert_ne(golden, "", "missing %s" % GoldenTables.MINI_MATRIX_PATH)
	var pairs: int = CharacterRoster.DUEL_CAST.size() * (CharacterRoster.DUEL_CAST.size() - 1)
	assert_eq(golden.split("\n", false).size(), pairs, "one short duel per side of every pair")
	assert_eq(CanonicalState.diff(golden, GoldenTables.mini_matrix()), "", "regenerate with tools/write_goldens.gd only for a deliberate change")
