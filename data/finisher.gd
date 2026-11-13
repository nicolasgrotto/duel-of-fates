class_name Finisher

enum Kind { NONE, DASH_THROUGH, WAIST, VERTICAL, DIAGONAL, PULL_CUT, CHARRED, BLAST, CHOKED, EXECUTION, SCISSORS, STAB, TWIN_BLADES, OVERHEAD, DOUBLE_ROTATION, WHIRL, CROSSED_EXECUTION, PRECISE_SENTENCE, GUARDIAN_DISARM, GUARDIAN_RETURN, GUARDIAN_COUNTER, GUARDIAN_BOW, AGGRESSOR_RISING, AGGRESSOR_THREE, AGGRESSOR_THROAT, COLOSSUS_CRUSH, COLOSSUS_CLEAVE, COLOSSUS_LEG, WASP_REVERSE, WASP_SWARM, WASP_CROSS, WASP_SPIRAL, FENCER_SALUTE, FENCER_TRIPLE, FENCER_LINE, FENCER_HEART, STRIKER_FEINT, STRIKER_ANSWER, STRIKER_BEHIND, STRIKER_DOUBLE, DANCER_LEAP, DANCER_LOW, DANCER_DESCENT, REAPER_WHEEL, REAPER_HOOK, REAPER_X, REAPER_CHEST, VERSATILE_SHOT_CUT, VERSATILE_TWO_SHOTS, VERSATILE_POINT_BLANK, X_CUT }

const CATALOG_PATH: String = "res://data/finishers/catalog.tres"
const UNFIT_FALLBACK: Kind = Kind.EXECUTION

static var _catalog: FinisherCatalog


static func catalog() -> FinisherCatalog:
	if _catalog == null:
		_catalog = load(CATALOG_PATH) as FinisherCatalog
	return _catalog


static func is_staged(kind: Kind) -> bool:
	var entry: FinisherEntry = catalog().entry(kind)
	return entry != null and entry.is_staged()


static func steps_back(kind: Kind) -> bool:
	return catalog().staging(kind) == FinisherEntry.Staging.STEP_BACK


static func passes_behind(kind: Kind) -> bool:
	return catalog().staging(kind) == FinisherEntry.Staging.PASS_BEHIND


static func is_long(kind: Kind) -> bool:
	return catalog().long_ko(kind)


static func staged_kinds() -> Array[Kind]:
	return catalog().staged_kinds()


static func fits(kind: Kind, victim_weapon: WeaponData.Kind) -> bool:
	return kind != Kind.TWIN_BLADES or victim_weapon == WeaponData.Kind.SINGLE


static func suited(kind: Kind, victim_weapon: WeaponData.Kind) -> Kind:
	return kind if fits(kind, victim_weapon) else UNFIT_FALLBACK


static func kind_of(id: StringName) -> Kind:
	return Kind.get(String(id).to_upper(), Kind.NONE)


static func id_of(kind: Kind) -> StringName:
	return StringName(String(Kind.find_key(kind)).to_lower())
