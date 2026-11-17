extends TestCase

const STYLE_DIR: String = "res://data/styles"
const MARKS: Dictionary = {
	"✓": CombatStyleData.Compatibility.COMPATIBLE,
	"◐": CombatStyleData.Compatibility.SPECIFIC,
	"✗": CombatStyleData.Compatibility.INCOMPATIBLE,
	"?": CombatStyleData.Compatibility.UNRATED,
}
const APPROVED_MATRIX: Dictionary = {
	&"technical": ["✓", "✓", "✓", "?", "?", "✓"],
	&"aggressive": ["✓", "?", "?", "✓", "?", "?"],
	&"defensive": ["?", "✓", "?", "✓", "?", "?"],
	&"acrobatic": ["✓", "?", "?", "◐", "✓", "?"],
	&"heavy": ["✓", "✗", "✗", "✗", "?", "?"],
}
const APPROVED_STYLES: Dictionary = {
	&"guardian": &"technical", &"elder": &"technical", &"foretold": &"technical", &"foretold_eclipse": &"technical",
	&"holster": &"technical", &"sovereign": &"technical", &"lance": &"technical", &"echo": &"technical",
	&"corsair": &"technical", &"lynx": &"technical",
	&"shadow": &"aggressive", &"awakened_shadow": &"aggressive", &"wasp": &"aggressive",
	&"mirror": &"defensive", &"ember": &"defensive",
	&"heron": &"acrobatic", &"reaper": &"acrobatic",
	&"bastion": &"heavy", &"forge": &"heavy",
}
const APPROVED_UNRATED_PAIRS: Array[StringName] = []
const DEFAULT_POOLS: Dictionary = {
	&"technical": &"guardian", &"aggressive": &"aggressor", &"defensive": &"fencer", &"acrobatic": &"dancer", &"heavy": &"colossus",
}
const INHERITED_SLOTS: Dictionary = {
	&"holster": [&"light_chain", &"heavy", &"forward_heavy"],
}
const STYLE_MODELS: Dictionary = {&"technical": &"guardian"}


func _style(id: StringName) -> CombatStyleData:
	return load(STYLE_DIR.path_join("%s.tres" % id)) as CombatStyleData


func test_the_five_styles_reproduce_the_approved_compatibility_matrix() -> void:
	var files: PackedStringArray = DirAccess.get_files_at(STYLE_DIR)
	var found: Array[StringName] = []
	for file in files:
		if file.ends_with(".tres"):
			found.append(StringName(file.get_basename()))
	found.sort()
	var expected: Array[StringName] = []
	expected.assign(APPROVED_MATRIX.keys())
	expected.sort()
	assert_eq(found, expected)
	for id in APPROVED_MATRIX:
		var style: CombatStyleData = _style(id)
		assert_eq(style.id, id)
		assert_eq(style.compatibility.size(), CombatStyleData.WeaponRow.size(), String(id))
		for row in CombatStyleData.WeaponRow.size():
			assert_eq(style.compatibility[row], MARKS[APPROVED_MATRIX[id][row]], "%s %s" % [id, CombatStyleData.WeaponRow.keys()[row]])


func test_every_character_points_at_the_approved_style() -> void:
	for id in APPROVED_STYLES:
		var character: CharacterData = CharacterRoster.character(id)
		assert_true(character.combat_style != null, String(id))
		assert_eq(character.combat_style.id, APPROVED_STYLES[id], String(id))


func test_no_character_sits_on_an_incompatible_or_unapproved_cell() -> void:
	for id in APPROVED_STYLES:
		var character: CharacterData = CharacterRoster.character(id)
		var cell: CombatStyleData.Compatibility = character.combat_style.compatibility_with(character.weapon)
		assert_ne(cell, CombatStyleData.Compatibility.INCOMPATIBLE, String(id))
		if cell != CombatStyleData.Compatibility.COMPATIBLE:
			assert_true(APPROVED_UNRATED_PAIRS.has(id), "%s needs approval for %s" % [id, CombatStyleData.Compatibility.keys()[cell]])


func test_weapon_rows_follow_kind_hands_and_sidearm() -> void:
	var expected: Dictionary = {
		&"guardian": CombatStyleData.WeaponRow.SINGLE_TWO_HANDS, &"holster": CombatStyleData.WeaponRow.SINGLE_TWO_HANDS,
		&"bastion": CombatStyleData.WeaponRow.SINGLE_TWO_HANDS, &"mirror": CombatStyleData.WeaponRow.SINGLE_ONE_HAND,
		&"corsair": CombatStyleData.WeaponRow.SINGLE_SIDEARM, &"lynx": CombatStyleData.WeaponRow.SINGLE_SIDEARM,
		&"wasp": CombatStyleData.WeaponRow.DUAL, &"ember": CombatStyleData.WeaponRow.DUAL,
		&"reaper": CombatStyleData.WeaponRow.STAFF, &"lance": CombatStyleData.WeaponRow.LANCE,
	}
	for id in expected:
		assert_eq(CombatStyleData.row_of(CharacterRoster.character(id).weapon), expected[id], String(id))


func test_each_style_offers_a_default_pool_and_the_shared_moves() -> void:
	var common: CharacterData = CharacterRoster.character(&"guardian")
	for id in DEFAULT_POOLS:
		var style: CombatStyleData = _style(id)
		assert_eq(style.finisher_pool.id, DEFAULT_POOLS[id], String(id))
		assert_true(style.ai_profile != null, String(id))
		for slot in [&"counter", &"shove", &"aerial_light", &"aerial_heavy"]:
			assert_true(is_same(style.get(slot), common.get(slot)), "%s %s" % [id, slot])


func test_the_cast_keeps_every_value_as_an_override_except_the_inherited_slots() -> void:
	for id in APPROVED_STYLES:
		var source: CharacterData = CharacterRoster.source(id)
		var inherited: Array = INHERITED_SLOTS.get(id, [])
		for slot in StyleMoves.SLOTS:
			assert_eq(StyleMoves.is_unset(source.get(slot)), inherited.has(slot), "%s %s" % [id, slot])
		var paced: bool = source.combat_style.cadence != null and not source.combat_style.cadence.is_neutral()
		if inherited.is_empty() and not paced:
			assert_true(is_same(CharacterResolver.resolve(source), source), String(id))


func test_the_holster_takes_the_guardian_moves_from_the_technical_style() -> void:
	var guardian: CharacterData = CharacterRoster.character(STYLE_MODELS[&"technical"])
	var holster: CharacterData = CharacterRoster.character(&"holster")
	assert_true(is_same(holster.heavy, guardian.heavy))
	assert_true(is_same(holster.forward_heavy, guardian.forward_heavy))
	assert_eq(holster.light_chain.size(), guardian.light_chain.size())
	for i in guardian.light_chain.size():
		assert_true(is_same(holster.light_chain[i], guardian.light_chain[i]), "light %d" % i)
	for slot in [&"light_chain", &"heavy", &"forward_heavy"]:
		assert_false(StyleMoves.is_unset(_style(&"technical").get(slot)), String(slot))


func test_the_style_fills_only_the_empty_slots_of_a_copy() -> void:
	var source: CharacterData = CharacterRoster.character(&"guardian").duplicate() as CharacterData
	source.counter = null
	source.light_chain = []
	var resolved: CharacterData = CharacterResolver.resolve(source)
	assert_false(is_same(resolved, source))
	assert_true(source.counter == null)
	assert_true(source.light_chain.is_empty())
	assert_true(is_same(resolved.counter, source.combat_style.counter))
	assert_eq(resolved.light_chain, source.combat_style.light_chain)
	assert_false(is_same(resolved.light_chain, source.combat_style.light_chain))
	assert_true(is_same(resolved.heavy, source.heavy))
	assert_true(is_same(resolved.finisher_pool, source.finisher_pool))


func test_a_weapon_variant_wins_over_the_style_and_loses_to_the_character() -> void:
	var guardian: CharacterData = CharacterRoster.character(&"guardian")
	var variant: StyleVariant = StyleVariant.new()
	variant.weapon_row = CombatStyleData.WeaponRow.SINGLE_TWO_HANDS
	variant.counter = guardian.shove
	variant.heavy = guardian.forward_heavy
	var style: CombatStyleData = guardian.combat_style.duplicate() as CombatStyleData
	style.variants = [variant]
	var source: CharacterData = guardian.duplicate() as CharacterData
	source.combat_style = style
	source.counter = null
	var resolved: CharacterData = CharacterResolver.resolve(source)
	assert_true(is_same(resolved.counter, guardian.shove))
	assert_true(is_same(resolved.heavy, guardian.heavy))
	assert_true(guardian.combat_style.variants.is_empty())
