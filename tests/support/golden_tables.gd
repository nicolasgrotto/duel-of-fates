class_name GoldenTables
extends RefCounted

const FINISHERS_PATH: String = "res://tests/golden/finishers.txt"
const MINI_MATRIX_PATH: String = "res://tests/golden/mini_matrix.txt"
const MINI_MATRIX_SEED: int = 7
const MINI_MATRIX_SECONDS: float = 20.0
const MINI_MATRIX_DIFFICULTY: AiDifficultyData = preload("res://data/balance/ai/difficulty_hard.tres")
const MINI_MATRIX_EVENTS: Array[CombatEvent.Type] = [CombatEvent.Type.HIT, CombatEvent.Type.BLOCK, CombatEvent.Type.PARRY, CombatEvent.Type.CLASH, CombatEvent.Type.BLADE_LOCK_STARTED, CombatEvent.Type.BLADE_PRESS_STARTED, CombatEvent.Type.DEATH]
const CHARACTERS_DIR: String = "res://tests/golden/characters"
const SEEDS: Array[int] = [7, 101, 2027]
const STRIKES: Array[StringName] = [&"light", &"heavy", &"forward_heavy", &"technique"]
const STRIKE_GAPS: Dictionary = {&"light": 40.0, &"heavy": 70.0, &"forward_heavy": 70.0, &"technique": 200.0}
const EXTRA_CHARACTERS: Array[StringName] = [&"awakened_shadow", &"holster", &"foretold_eclipse"]
const PROTAGONIST_NAME: String = "golden"
const DEATH_TICKS: int = 120


static func finishers() -> String:
	var lines: PackedStringArray = []
	var loaded: Dictionary = {}
	for id in CharacterRoster.IDS:
		loaded[id] = CharacterRoster.character(id)
	for killer in CharacterRoster.IDS:
		for victim in CharacterRoster.IDS:
			var cast: Array[CharacterData] = [loaded[killer], loaded[victim]]
			for match_seed in SEEDS:
				_finisher_rows(cast, match_seed, lines)
	return "\n".join(lines) + "\n"


static func mini_matrix() -> String:
	var lines: PackedStringArray = []
	var loaded: Dictionary = {}
	for id in CharacterRoster.DUEL_CAST:
		loaded[id] = CharacterRoster.character(id)
	var config: CombatConfig = DuelFixture.CONFIG
	var difficulties: Array[AiDifficultyData] = [MINI_MATRIX_DIFFICULTY, MINI_MATRIX_DIFFICULTY]
	for first in CharacterRoster.DUEL_CAST:
		for second in CharacterRoster.DUEL_CAST:
			if first == second:
				continue
			var cast: Array[CharacterData] = [loaded[first], loaded[second]]
			var duel: HeadlessDuel = HeadlessDuel.new(config, cast, difficulties, MINI_MATRIX_SEED)
			var winner: int = duel.run(MINI_MATRIX_SECONDS)
			lines.append("%s.%s = %s" % [first, second, _mini_matrix_row(duel, winner)])
	return "
".join(lines) + "
"


static func _mini_matrix_row(duel: HeadlessDuel, winner: int) -> String:
	var counts: PackedStringArray = []
	for type in MINI_MATRIX_EVENTS:
		counts.append("%s=%d" % [CombatEvent.Type.keys()[type].to_lower(), duel.count(type)])
	return "winner=%d ticks=%d %s health=%.3f/%.3f" % [winner, duel.sim.tick, " ".join(counts), duel.sim.fighters[0].health, duel.sim.fighters[1].health]


static func characters() -> Dictionary:
	var texts: Dictionary = {}
	for id in CharacterRoster.IDS + EXTRA_CHARACTERS:
		texts[String(id)] = CanonicalState.of_resource(CharacterResolver.resolve(CharacterRoster.character(id)))
	for style in StoryCampaign.CAMPAIGN.styles.size():
		var campaign: StoryCampaign = StoryCampaign.create(PROTAGONIST_NAME, 0, style, 0, 0, 1)
		texts["protagonist_%s" % StoryCampaign.CAMPAIGN.styles[style].character.id] = CanonicalState.of_resource(campaign.protagonist())
	return texts


static func character_path(name: String) -> String:
	return "%s/%s.txt" % [CHARACTERS_DIR, name]


static func read(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	return FileAccess.get_file_as_string(path)


static func write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path).get_base_dir())
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


static func _finisher_rows(cast: Array[CharacterData], match_seed: int, lines: PackedStringArray) -> void:
	var rules: MatchRules = MatchRules.new()
	rules.rounds_to_win = 1
	var duel: DuelFixture = DuelFixture.create(rules, null, match_seed, cast)
	duel.skip_intro()
	var start: Dictionary = duel.sim.capture()
	for strike in STRIKES:
		duel.sim.restore(start)
		duel.release(0)
		duel.release(1)
		duel.clear_log()
		lines.append("%s.%s.%s.%d = %s" % [cast[0].id, cast[1].id, strike, match_seed, _strike(duel, strike)])


static func _strike(duel: DuelFixture, strike: StringName) -> String:
	duel.place(STRIKE_GAPS[strike])
	duel.fighter(1).health = 1.0
	var forward: bool = strike == &"forward_heavy" or strike == &"technique"
	duel.intents[0].move_x = duel.fighter(0).facing if forward else 0
	match strike:
		&"light":
			duel.press(0, Intent.Command.LIGHT)
		&"technique":
			duel.press(0, Intent.Command.SPECIAL)
		_:
			duel.press(0, Intent.Command.HEAVY)
	duel.step(1)
	duel.intents[0].move_x = 0
	duel.step_until(func() -> bool: return duel.count_events(CombatEvent.Type.DEATH) > 0, DEATH_TICKS)
	var death: Dictionary = duel.last_event(CombatEvent.Type.DEATH)
	if death.is_empty():
		return "no_death"
	var killer: FighterState = duel.fighter(death["source"])
	var victim: FighterState = duel.fighter(death["target"])
	return "%s staging=%s long=%s limb=%s killer=%d gap=%.3f tick=%d" % [
		Finisher.Kind.keys()[victim.finisher_kind], _staging(victim.finisher_kind), duel.sim.long_cinematic,
		MoveData.Limb.keys()[victim.finisher_limb], death["source"], (victim.x - killer.x) * killer.facing, death["tick"],
	]


static func _staging(kind: Finisher.Kind) -> String:
	if kind == Finisher.Kind.NONE:
		return "none"
	if kind == Finisher.Kind.DASH_THROUGH or Finisher.passes_behind(kind):
		return "behind"
	if Finisher.steps_back(kind):
		return "step_back"
	if Finisher.is_staged(kind):
		return "in_front"
	return "free"
