extends TestCase

const OPENING_GAP: float = 90.0


func _blockstun_after_light(defender_id: StringName) -> int:
	var duel: DuelFixture = DuelFixture.versus(&"guardian", defender_id)
	duel.hold(1, Intent.Command.BLOCK)
	duel.step(12)
	duel.place(OPENING_GAP)
	duel.clear_log()
	duel.press(0, Intent.Command.LIGHT)
	duel.step_until(func() -> bool: return duel.count_events(CombatEvent.Type.BLOCK) > 0, 60)
	assert_eq(duel.count_events(CombatEvent.Type.BLOCK), 1, "%s blocked" % defender_id)
	return duel.fighter(1).stun_ticks


func test_only_the_heavy_style_has_a_firm_guard() -> void:
	for id in CharacterRoster.IDS + CharacterRoster.VARIANTS:
		var data: CharacterData = CharacterRoster.character(id)
		assert_eq(data.firm_guard() > 0.0, data.combat_style.id == &"heavy", String(id))


func test_a_firm_guard_leaves_blockstun_sooner() -> void:
	var blockstun: float = CharacterRoster.character(&"guardian").light_chain[0].blockstun
	var regular: int = _blockstun_after_light(&"mirror")
	for id in [&"bastion", &"forge"]:
		var firm: float = CharacterRoster.character(id).firm_guard()
		var saved: int = Ticks.from_seconds(blockstun) - Ticks.from_seconds(blockstun - firm)
		assert_gt(saved, 0, "%s saves ticks" % id)
		assert_eq(_blockstun_after_light(id), regular - saved, String(id))


func test_a_regular_guard_keeps_the_move_blockstun() -> void:
	var blockstun: float = CharacterRoster.character(&"guardian").light_chain[0].blockstun
	var regular: int = _blockstun_after_light(&"mirror")
	assert_true(regular > 0 and regular <= Ticks.from_seconds(blockstun))
