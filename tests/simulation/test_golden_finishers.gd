extends TestCase


func test_finisher_table_matches_the_golden() -> void:
	var golden: String = GoldenTables.read(GoldenTables.FINISHERS_PATH)
	assert_ne(golden, "", "missing %s" % GoldenTables.FINISHERS_PATH)
	assert_eq(CanonicalState.diff(golden, GoldenTables.finishers()), "", "regenerate with tools/write_goldens.gd only for a deliberate change")
