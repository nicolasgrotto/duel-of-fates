extends TestCase

const TABLE: ImpactTable = preload("res://data/impacts/impact_table.tres")
const HARD: AiDifficultyData = preload("res://data/balance/ai/difficulty_hard.tres")
const REACTION_STATES: Array[FighterState.State] = [
	FighterState.State.HIT, FighterState.State.STAGGERED, FighterState.State.STUNNED, FighterState.State.HELD,
]
const REACTION_EVENTS: Array[CombatEvent.Type] = [
	CombatEvent.Type.HIT, CombatEvent.Type.BOLT_HIT, CombatEvent.Type.POWER_HIT, CombatEvent.Type.GUARD_BREAK,
	CombatEvent.Type.CLASH, CombatEvent.Type.TECHNIQUE_CLASH, CombatEvent.Type.BLADE_LOCK_ENDED, CombatEvent.Type.BLADE_PRESS_ENDED,
	CombatEvent.Type.DISENGAGE, CombatEvent.Type.SHOVE, CombatEvent.Type.PERFECT_PARRY, CombatEvent.Type.RESPONSE,
]
const DUEL_SECONDS: float = 90.0
const CATEGORIES: int = 13
const MAX_REPORTED: int = 8


func _event(type: CombatEvent.Type, source: int, target: int) -> CombatEvent:
	var event: CombatEvent = CombatEvent.new()
	event.type = type
	event.source = source
	event.target = target
	return event


func _power(kind: PowerData.Kind) -> PowerData:
	var power: PowerData = PowerData.new()
	power.kind = kind
	return power


func _read(event: CombatEvent, viewer: int) -> StringName:
	var reading: ImpactReading = ImpactReading.new()
	if not ImpactClassifier.classify(TABLE, event, viewer, false, 0, reading):
		return &""
	return reading.id()


func test_table_names_thirteen_categories() -> void:
	var ids: Dictionary = {}
	for kind in TABLE.by_event.values() + TABLE.by_power.values() + TABLE.by_technique.values() + [TABLE.blade]:
		ids[kind.id] = true
	assert_eq(ids.size(), CATEGORIES)


func test_every_reaction_event_has_a_rule() -> void:
	for type in REACTION_EVENTS:
		if type == CombatEvent.Type.POWER_HIT:
			continue
		assert_true(TABLE.by_event.has(type), "event %s" % CombatEvent.Type.keys()[type])


func test_every_power_kind_is_read_or_silent() -> void:
	for kind in PowerData.Kind.values():
		var read: bool = TABLE.by_power.has(kind)
		var silent: bool = TABLE.silent_powers.has(kind)
		assert_true(read != silent, "power %s" % PowerData.Kind.keys()[kind])


func test_lightning_reads_as_shock_and_is_sustained() -> void:
	var event: CombatEvent = _event(CombatEvent.Type.POWER_HIT, 0, 1)
	event.power = _power(PowerData.Kind.LIGHTNING)
	var reading: ImpactReading = ImpactReading.new()
	assert_true(ImpactClassifier.classify(TABLE, event, 1, false, 7, reading))
	assert_eq(reading.id(), &"shock")
	assert_true(reading.sustained)
	assert_eq(reading.tick, 7)


func test_blade_hit_keeps_weight_line_and_side() -> void:
	var event: CombatEvent = _event(CombatEvent.Type.HIT, 0, 1)
	event.move = DuelFixture.GUARDIAN.heavy
	event.heavy = true
	var reading: ImpactReading = ImpactReading.new()
	assert_true(ImpactClassifier.classify(TABLE, event, 1, true, 0, reading))
	assert_eq(reading.id(), &"blade")
	assert_true(reading.heavy)
	assert_true(reading.behind)
	assert_eq(reading.line, DuelFixture.GUARDIAN.heavy.cut)


func test_guard_shot_reads_as_bolt() -> void:
	var event: CombatEvent = _event(CombatEvent.Type.HIT, 0, 1)
	event.move = MoveData.new()
	event.move.kind = MoveData.Kind.TECHNIQUE
	event.move.technique_style = MoveData.TechniqueStyle.SHOT
	assert_eq(_read(event, 1), &"bolt")


func test_perfect_parry_is_felt_by_the_attacker() -> void:
	var event: CombatEvent = _event(CombatEvent.Type.PERFECT_PARRY, 0, 1)
	assert_eq(_read(event, 0), &"parry_recoil")
	assert_eq(_read(event, 1), &"")


func test_clash_is_felt_by_both() -> void:
	var event: CombatEvent = _event(CombatEvent.Type.CLASH, 0, 1)
	assert_eq(_read(event, 0), &"clash")
	assert_eq(_read(event, 1), &"clash")


func test_hit_is_not_felt_by_the_attacker() -> void:
	var event: CombatEvent = _event(CombatEvent.Type.HIT, 0, 1)
	event.move = DuelFixture.GUARDIAN.light_chain[0]
	assert_eq(_read(event, 0), &"")


func test_every_reaction_in_duels_has_a_known_reading() -> void:
	var problems: PackedStringArray = []
	var seen: Dictionary = {}
	var reading: ImpactReading = ImpactReading.new()
	var rivals: Array[StringName] = CharacterRoster.IDS + CharacterRoster.VARIANTS
	for index in rivals.size():
		var characters: Array[CharacterData] = [CharacterRoster.character(rivals[index]), CharacterRoster.character(rivals[(index + 5) % rivals.size()])]
		var duel: HeadlessDuel = HeadlessDuel.new(DuelFixture.CONFIG, characters, [HARD, HARD] as Array[AiDifficultyData], 4100 + index)
		var max_ticks: int = Ticks.from_seconds(DUEL_SECONDS)
		var previous: Array[int] = [-1, -1]
		var previous_ticks: Array[int] = [0, 0]
		while duel.sim.phase != MatchSimulation.Phase.OVER and duel.sim.tick < max_ticks:
			for c in 2:
				duel.controllers[c].produce(duel.sim, c, duel.intents[c])
			duel.sim.step(duel.intents[0], duel.intents[1])
			var read: Array[bool] = [false, false]
			for e in duel.sim.event_count:
				var event: CombatEvent = duel.sim.events[e]
				if not REACTION_EVENTS.has(event.type):
					continue
				for viewer in 2:
					if not TABLE.reacts(event, viewer):
						continue
					if ImpactClassifier.classify(TABLE, event, viewer, false, duel.sim.tick, reading):
						read[viewer] = true
						seen[reading.id()] = true
					elif problems.size() < MAX_REPORTED:
						problems.append("%s: unknown %s" % [characters[viewer].id, CombatEvent.Type.keys()[event.type]])
			for viewer in 2:
				var fighter: FighterState = duel.sim.fighters[viewer]
				var entered: bool = REACTION_STATES.has(fighter.state) and (fighter.state != previous[viewer] or fighter.state_ticks < previous_ticks[viewer])
				if entered and not read[viewer] and problems.size() < MAX_REPORTED:
					problems.append("%s entered %s without a reading (tick %d)" % [fighter.character.id, FighterState.State.keys()[fighter.state], duel.sim.tick])
				previous[viewer] = fighter.state
				previous_ticks[viewer] = fighter.state_ticks
	assert_eq(problems, PackedStringArray(), "; ".join(problems))
	assert_gt(seen.size(), 6.0, "categories seen: %s" % str(seen.keys()))


func test_thrown_blade_and_wave_read_as_blade() -> void:
	for style in [MoveData.TechniqueStyle.THROW, MoveData.TechniqueStyle.WAVE]:
		var event: CombatEvent = _event(CombatEvent.Type.HIT, 0, 1)
		event.move = MoveData.new()
		event.move.kind = MoveData.Kind.TECHNIQUE
		event.move.technique_style = style
		assert_eq(_read(event, 1), &"blade")
