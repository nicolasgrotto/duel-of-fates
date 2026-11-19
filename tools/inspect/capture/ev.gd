extends RefCounted

const Sets := preload("res://tools/inspect/capture/sets.gd")
const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const HERO: int = 0
const RIVAL: int = 1
const LEAD_IN: int = 20
const PHASES: PackedStringArray = ["startup", "active", "recovery"]
const LIGHT_PRESS_EVERY: int = 6
const LIGHT_PRESSES: int = 8
const HEAVY_CHAIN_PRESSES: int = 12
const HEAVY_CHAIN_EVERY: int = 4
const PERFECT_LEAD: int = 2
const PARRY_LEAD: int = 8
const EVADE_LEAD: int = 1
const DOUBLE_JUMP_AT: int = 16
const AIR_ACTION_AT: int = 12
const LONG_HOLD: int = 150
const LOCK_PRESS_START: int = 4
const LOCK_PRESS_EVERY: int = 5
const LOCK_PRESSES: int = 20
const DISENGAGE_MARGIN: int = 12
const COMBAT: CombatConfig = preload("res://data/balance/combat_config.tres")
const STORM: PowerData = preload("res://data/powers/storm.tres")
const REPULSE: PowerData = preload("res://data/powers/repulse.tres")
const PULL: PowerData = preload("res://data/powers/pull.tres")
const THROW: PowerData = preload("res://data/powers/throw.tres")
const FRACTURE: PowerData = preload("res://data/powers/fracture.tres")
const FREEZE: PowerData = preload("res://data/powers/freeze.tres")
const CHOKE: PowerData = preload("res://data/powers/choke.tres")
const MIND_TWIST: PowerData = preload("res://data/powers/mind_twist.tres")
const DRAIN: PowerData = preload("res://data/powers/drain.tres")
const LOW_FLOW: int = 3
const SHOCK_TICK: int = 55
const OVERLAY_TICK: int = 70

static var only: PackedStringArray = []
const HIGH_FLOW: int = 10
const STATES: PackedStringArray = [
	"guard_idle", "walk_forward", "walk_back", "heavy", "heavy_forward", "heavy_chain", "dash_slash",
	"aerial_light", "aerial_heavy", "plunge", "jump", "double_jump", "block_light", "block_heavy",
	"parry", "perfect_parry", "hit_light", "hit_heavy", "staggered", "stunned", "dodge_ground", "dodge_air",
	"dodge_spin", "evade", "evade_hold", "blade_lock", "disengage", "cast_power", "acrobatic_recovery",
	"finisher_victim", "finisher_executor",
]


func capture(stage: Stage, hero_id: StringName, folder: String, relative: String) -> Dictionary:
	var hero: CharacterData = Sets.character(hero_id)
	var rival: CharacterData = CharacterRoster.character(Stage.RIVAL)
	var reached: Dictionary = {}
	var unreachable: Dictionary = {}
	var logs: Dictionary = {}
	DirAccess.make_dir_recursive_absolute(folder)
	for scenario in scenarios(hero, rival):
		if scenario.has("unavailable"):
			for state: String in scenario["states"]:
				unreachable[state] = scenario["unavailable"]
			continue
		logs[scenario["id"]] = await _play(stage, hero_id, scenario, folder, relative, reached)
		for state: String in scenario["states"]:
			if not reached.has(state):
				unreachable[state] = "not reached in scenario %s" % scenario["id"]
	return {"order": state_order(hero), "reached": reached, "unreachable": unreachable, "ticks": logs}


func state_order(hero: CharacterData) -> PackedStringArray:
	var order: PackedStringArray = ["guard_idle", "walk_forward", "walk_back"]
	order.append_array(_light_states(hero))
	order.append_array(STATES.slice(3))
	return order


func scenarios(hero: CharacterData, rival: CharacterData) -> Array[Dictionary]:
	var rival_heavy: int = Ticks.from_seconds(rival.heavy.startup)
	var rival_light: int = Ticks.from_seconds(rival.light_chain[0].startup)
	var hero_heavy: int = Ticks.from_seconds(hero.heavy.startup)
	var contact: int = LEAD_IN + rival_heavy
	var list: Array[Dictionary] = [
		_scenario("idle", 90.0, 40, [], {"guard_idle": _state("IDLE")}),
		_scenario("walk_forward", 380.0, 60, [_cue(HERO, 0, 0, 1, 60)], {"walk_forward": func(row: Dictionary) -> bool: return row["state"] == "WALKING" and row["direction"] > 0}),
		_scenario("walk_back", 200.0, 60, [_cue(HERO, 0, 0, -1, 60)], {"walk_back": func(row: Dictionary) -> bool: return row["state"] == "WALKING" and row["direction"] < 0}),
		_light_chain(hero),
		_scenario("heavy", 70.0, 70, [_cue(HERO, 0, Intent.Command.HEAVY)], {"heavy": _move(hero.heavy)}),
		_optional("heavy_forward", hero.forward_heavy, "no forward heavy (CharacterData.forward_heavy)", 120.0, 80, [_cue(HERO, 0, Intent.Command.HEAVY, 1, 2)]),
		_heavy_chain(hero),
		_technique("dash_slash", hero, MoveData.TechniqueStyle.DASH),
		_scenario("aerial_light", 200.0, 50, [_cue(HERO, 0, Intent.Command.JUMP), _cue(HERO, AIR_ACTION_AT, Intent.Command.LIGHT)], {"aerial_light": _move(hero.aerial_light)}),
		_scenario("aerial_heavy", 200.0, 60, [_cue(HERO, 0, Intent.Command.JUMP), _cue(HERO, AIR_ACTION_AT, Intent.Command.HEAVY)], {"aerial_heavy": _move(hero.aerial_heavy)}),
		_technique("plunge", hero, MoveData.TechniqueStyle.PLUNGE),
		_scenario("jumps", 200.0, 90, [_cue(HERO, 0, Intent.Command.JUMP), _cue(HERO, DOUBLE_JUMP_AT, Intent.Command.JUMP)], {"jump": _state("JUMPING"), "double_jump": func(row: Dictionary) -> bool: return row["jumps"] >= 2}),
		_scenario("block_light", 70.0, 60, [_cue(HERO, 0, Intent.Command.BLOCK, 0, 60), _cue(RIVAL, LEAD_IN, Intent.Command.LIGHT)], {"block_light": _event("BLOCK")}),
		_scenario("block_heavy", 70.0, 80, [_cue(HERO, 0, Intent.Command.BLOCK, 0, 80), _cue(RIVAL, LEAD_IN, Intent.Command.HEAVY)], {"block_heavy": _event("BLOCK")}),
		_scenario("parry", 60.0, 80, [_cue(RIVAL, LEAD_IN, Intent.Command.HEAVY), _cue(HERO, contact - PARRY_LEAD, Intent.Command.BLOCK)], {"parry": _event("PARRY")}),
		_scenario("perfect_parry", 60.0, 80, [_cue(RIVAL, LEAD_IN, Intent.Command.HEAVY), _cue(HERO, contact - PERFECT_LEAD, Intent.Command.BLOCK)], {"perfect_parry": _event("PERFECT_PARRY")}),
		_scenario("hit_light", 70.0, 60, [_cue(RIVAL, LEAD_IN, Intent.Command.LIGHT)], {"hit_light": _state("HIT")}),
		_scenario("hit_heavy", 60.0, 80, [_cue(RIVAL, LEAD_IN, Intent.Command.HEAVY)], {"hit_heavy": _state("HIT")}),
		_scenario("staggered", 30.0, 70, [_cue(RIVAL, LEAD_IN, Intent.Command.BLOCK | Intent.Command.LIGHT)], {"staggered": _state("STAGGERED")}),
		_scenario("stunned", 60.0, 120, [_cue(HERO, 0, Intent.Command.BLOCK, 0, 120), _cue(RIVAL, LEAD_IN, Intent.Command.HEAVY)], {"stunned": _state("STUNNED")}, func(sim: MatchSimulation) -> void: sim.fighters[HERO].vigor = 0.0),
		_scenario("dodge_ground", 120.0, 40, [_cue(HERO, 0, Intent.Command.DODGE)], {"dodge_ground": _dodge("GROUND")}),
		_scenario("dodge_air", 200.0, 50, [_cue(HERO, 0, Intent.Command.JUMP), _cue(HERO, AIR_ACTION_AT, Intent.Command.DODGE)], {"dodge_air": _dodge("AIR")}),
		_scenario("dodge_spin", 40.0, 50, [_cue(HERO, 0, Intent.Command.DODGE, 1, 2)], {"dodge_spin": _dodge("SPIN")}),
		_scenario("evade", 70.0, 70, [_cue(RIVAL, LEAD_IN, Intent.Command.LIGHT), _cue(HERO, LEAD_IN + rival_light - EVADE_LEAD, Intent.Command.EVADE)], {"evade": _dodge("EVADE"), "evade_hold": func(row: Dictionary) -> bool: return row["evade_hold"]}),
		_scenario("blade_lock", 30.0, 240, _blade_lock_cues(rival_heavy, hero_heavy), {"blade_lock": _state("BLADE_LOCK"), "acrobatic_recovery": func(row: Dictionary) -> bool: return row["tumble"]}),
		_scenario("disengage", 30.0, 160, _disengage_cues(rival_heavy, hero_heavy), {"disengage": _move(BladeLockConfig.DISENGAGE_MOVE)}),
		_scenario("cast_power", 150.0, 90, [_cue(HERO, 0, Intent.Command.POWER)], {"cast_power": func(row: Dictionary) -> bool: return row["state"] == "CASTING" or row["state"] == "CHANNELING"}, func(sim: MatchSimulation) -> void: sim.fighters[HERO].flow = 100.0),
		_scenario("hit_lightning_t1", 150.0, 110, [_cue(RIVAL, LEAD_IN, Intent.Command.POWER, 0, 70)], {"hit_lightning_t1": _state_from("HIT", SHOCK_TICK)}, _both_flow(LOW_FLOW)),
		_scenario("hit_lightning_t4", 150.0, 110, [_cue(RIVAL, LEAD_IN, Intent.Command.POWER, 0, 70)], {"hit_lightning_t4": _state_from("HIT", SHOCK_TICK)}, _both_flow(HIGH_FLOW)),
		_scenario("hit_storm", 120.0, 240, [_cue(RIVAL, LEAD_IN, Intent.Command.POWER)], {"hit_storm": _settled("STAGGERED", 4)}, _rival_power(STORM, HIGH_FLOW)),
		_scenario("hit_repulse", 120.0, 120, [_cue(RIVAL, LEAD_IN, Intent.Command.POWER)], {"hit_repulse": _settled("STAGGERED", 8)}, _rival_power(REPULSE, HIGH_FLOW)),
		_scenario("hit_pull", 260.0, 110, [_cue(RIVAL, LEAD_IN, Intent.Command.POWER)], {"hit_pull": _settled("STAGGERED", 8)}, _rival_power(PULL, HIGH_FLOW)),
		_scenario("hit_throw", 300.0, 140, [_cue(RIVAL, LEAD_IN, Intent.Command.POWER)], {"hit_throw": _settled("HIT", 6)}, _rival_power(THROW, HIGH_FLOW)),
		_scenario("hit_fracture", 200.0, 160, [_cue(RIVAL, LEAD_IN, Intent.Command.POWER)], {"hit_fracture": _settled("STAGGERED", 8)}, _rival_power(FRACTURE, HIGH_FLOW)),
		_scenario("hit_freeze", 150.0, 120, [_cue(RIVAL, LEAD_IN, Intent.Command.POWER)], {"hit_freeze": _settled("HELD", 8)}, _rival_power(FREEZE, HIGH_FLOW)),
		_scenario("hit_choke", 60.0, 120, [_cue(RIVAL, LEAD_IN, Intent.Command.POWER, 0, 80)], {"hit_choke": _settled("HELD", 20)}, _rival_power(CHOKE, HIGH_FLOW, LOW_FLOW)),
		_scenario("hit_mind", 150.0, 120, [_cue(RIVAL, LEAD_IN, Intent.Command.POWER)], {"hit_mind": _state_from("IDLE", OVERLAY_TICK)}, _rival_power(MIND_TWIST, HIGH_FLOW)),
		_scenario("hit_drain", 150.0, 120, [_cue(RIVAL, LEAD_IN, Intent.Command.POWER, 0, 80)], {"hit_drain": _state_from("IDLE", OVERLAY_TICK)}, _rival_power(DRAIN, HIGH_FLOW)),
		_rival_scenario("hit_bolt", &"lynx", 150.0, 90, [_cue(RIVAL, LEAD_IN, Intent.Command.SPECIAL, 1, 10)], {"hit_bolt": _settled("HIT", 6)}),
		_rival_scenario("hit_blade_throw", &"guardian", 150.0, 110, [_cue(RIVAL, LEAD_IN, Intent.Command.SPECIAL, -1, 10)], {"hit_blade_throw": _settled("HIT", 3)}),
		_finisher("finisher_executor", [_cue(HERO, LEAD_IN, Intent.Command.HEAVY)], RIVAL, func(row: Dictionary) -> bool: return row["rival"] == "DEAD" and row["rival_finisher"] != "NONE"),
		_finisher("finisher_victim", [_cue(RIVAL, LEAD_IN, Intent.Command.HEAVY)], HERO, func(row: Dictionary) -> bool: return row["state"] == "DEAD" and row["finisher"] != "NONE"),
	]
	if only.is_empty():
		return list
	var picked: Array[Dictionary] = []
	picked.assign(list.filter(func(scenario: Dictionary) -> bool: return only.has(scenario["id"])))
	return picked


func _rival_scenario(id: String, rival_id: StringName, distance: float, ticks: int, cues: Array[ExhibitionCue], states: Dictionary) -> Dictionary:
	var scenario: Dictionary = _scenario(id, distance, ticks, cues, states)
	scenario["rival_id"] = rival_id
	return scenario


func _both_flow(level: int) -> Callable:
	return func(sim: MatchSimulation) -> void:
		for fighter in sim.fighters:
			fighter.set_flow_level(level, COMBAT)
		sim.fighters[RIVAL].flow = 100.0


func _rival_power(power: PowerData, level: int, hero_level: int = -1) -> Callable:
	return func(sim: MatchSimulation) -> void:
		sim.fighters[RIVAL].powers[0] = power
		sim.fighters[RIVAL].set_flow_level(level, COMBAT)
		sim.fighters[HERO].set_flow_level(level if hero_level < 0 else hero_level, COMBAT)
		sim.fighters[RIVAL].flow = 100.0


func _scenario(id: String, distance: float, ticks: int, cues: Array[ExhibitionCue], states: Dictionary, setup: Callable = Callable(), finishing: bool = false) -> Dictionary:
	return {"id": id, "distance": distance, "ticks": ticks, "cues": cues, "states": states, "setup": setup, "finishing": finishing}


func _unavailable(id: String, states: PackedStringArray, reason: String) -> Dictionary:
	return {"id": id, "states": states, "unavailable": reason}


func _optional(state: String, move: MoveData, reason: String, distance: float, ticks: int, cues: Array[ExhibitionCue]) -> Dictionary:
	if move == null:
		return _unavailable(state, [state], reason)
	return _scenario(state, distance, ticks, cues, {state: _move(move)})


func _light_states(hero: CharacterData) -> PackedStringArray:
	var states: PackedStringArray = []
	for step in hero.light_chain.size():
		for phase in PHASES:
			states.append("light_%d_%s" % [step + 1, phase])
	return states


func _light_chain(hero: CharacterData) -> Dictionary:
	var cues: Array[ExhibitionCue] = [_cue(RIVAL, 0, Intent.Command.BLOCK, 0, LONG_HOLD)]
	for press in LIGHT_PRESSES:
		cues.append(_cue(HERO, LEAD_IN + press * LIGHT_PRESS_EVERY, Intent.Command.LIGHT))
	var states: Dictionary = {}
	for step in hero.light_chain.size():
		for phase in PHASES:
			states["light_%d_%s" % [step + 1, phase]] = _step(hero.light_chain[step], phase.to_upper())
	return _scenario("light_chain", 70.0, LONG_HOLD, cues, states)


func _blade_lock_cues(rival_heavy: int, hero_heavy: int) -> Array[ExhibitionCue]:
	var cues: Array[ExhibitionCue] = [_cue(RIVAL, LEAD_IN, Intent.Command.HEAVY), _cue(HERO, LEAD_IN + rival_heavy - hero_heavy, Intent.Command.HEAVY)]
	for press in LOCK_PRESSES:
		cues.append(_cue(RIVAL, LEAD_IN + rival_heavy + LOCK_PRESS_START + press * LOCK_PRESS_EVERY, Intent.Command.LIGHT))
	return cues


func _disengage_cues(rival_heavy: int, hero_heavy: int) -> Array[ExhibitionCue]:
	var lock_at: int = LEAD_IN + rival_heavy + DISENGAGE_MARGIN + Ticks.from_seconds(COMBAT.blade_lock.disengage_after)
	return [_cue(RIVAL, LEAD_IN, Intent.Command.HEAVY), _cue(HERO, LEAD_IN + rival_heavy - hero_heavy, Intent.Command.HEAVY), _cue(HERO, lock_at, Intent.Command.HEAVY)]


func _heavy_chain(hero: CharacterData) -> Dictionary:
	if hero.heavy.chained(ChainRoute.Trigger.HEAVY) == null:
		return _unavailable("heavy_chain", ["heavy_chain"], "no heavy chain (heavy route in MoveData.routes)")
	var cues: Array[ExhibitionCue] = [_cue(RIVAL, 0, Intent.Command.BLOCK, 0, LONG_HOLD), _cue(HERO, LEAD_IN, Intent.Command.HEAVY)]
	for press in HEAVY_CHAIN_PRESSES:
		cues.append(_cue(HERO, 2 * LEAD_IN + press * HEAVY_CHAIN_EVERY, Intent.Command.HEAVY))
	return _scenario("heavy_chain", 70.0, LONG_HOLD, cues, {"heavy_chain": _move(hero.heavy.chained(ChainRoute.Trigger.HEAVY))})


func _technique(state: String, hero: CharacterData, style: MoveData.TechniqueStyle) -> Dictionary:
	var reason: String = "no %s technique" % MoveData.TechniqueStyle.keys()[style]
	if hero.technique_air != null and hero.technique_air.technique_style == style:
		return _scenario(state, 200.0, 90, [_cue(HERO, 0, Intent.Command.JUMP), _cue(HERO, AIR_ACTION_AT, Intent.Command.SPECIAL)], {state: _move(hero.technique_air)})
	for direction in [1, -1]:
		var move: MoveData = hero.technique_forward if direction > 0 else hero.technique_back
		if move != null and move.technique_style == style:
			return _scenario(state, 200.0, 90, [_cue(HERO, 0, Intent.Command.SPECIAL, direction, 2)], {state: _move(move)})
	return _unavailable(state, [state], reason)


func _finisher(state: String, cues: Array[ExhibitionCue], victim: int, reached: Callable) -> Dictionary:
	return _scenario(state, 60.0, 260, cues, {state: reached}, func(sim: MatchSimulation) -> void: sim.fighters[victim].health = 1.0, true)


func _cue(fighter: int, at: int, command: int, move: int = 0, hold: int = 1) -> ExhibitionCue:
	var cue: ExhibitionCue = ExhibitionCue.new()
	cue.fighter = fighter
	cue.at = at
	cue.command = command
	cue.move = move
	cue.hold = hold
	return cue


func _state(name: String) -> Callable:
	return func(row: Dictionary) -> bool: return row["state"] == name


func _settled(name: String, ticks: int) -> Callable:
	return func(row: Dictionary) -> bool: return row["state"] == name and row["state_ticks"] >= ticks


func _state_from(name: String, tick: int) -> Callable:
	return func(row: Dictionary) -> bool: return row["state"] == name and row["tick"] >= tick


func _dodge(kind: String) -> Callable:
	return func(row: Dictionary) -> bool: return row["state"] == "DODGING" and row["dodge"] == kind


func _move(move: MoveData) -> Callable:
	var id: String = String(move.id)
	return func(row: Dictionary) -> bool: return row["move"] == id


func _step(move: MoveData, phase: String) -> Callable:
	var id: String = String(move.id)
	return func(row: Dictionary) -> bool: return row["move"] == id and row["phase"] == phase


func _event(name: String) -> Callable:
	return func(row: Dictionary) -> bool: return (row["events"] as PackedStringArray).has(name)


func _play(stage: Stage, hero_id: StringName, scenario: Dictionary, folder: String, relative: String, reached: Dictionary) -> Array:
	await stage.open(hero_id, scenario["distance"], false, scenario["finishing"], scenario.get("rival_id", Stage.RIVAL))
	var setup: Callable = scenario["setup"]
	if setup.is_valid():
		setup.call(stage.screen.sim)
	var bout: ExhibitionBout = ExhibitionBout.new()
	bout.cues = scenario["cues"]
	var controllers: Array[FighterController] = [ChoreographyController.new(bout, HERO), ChoreographyController.new(bout, RIVAL)]
	stage.use_controllers(controllers)
	var ticks_log: Array = []
	var states: Dictionary = scenario["states"]
	for tick in scenario["ticks"]:
		await stage.tick()
		var row: Dictionary = _row(stage, tick)
		ticks_log.append([tick, row["state"], row["phase"], row["move"], row["dodge"], ",".join(row["events"])])
		for state: String in states:
			if not reached.has(state) and (states[state] as Callable).call(row):
				var file: String = state + ".png"
				stage.native_image().save_png(folder.path_join(file))
				var points: Dictionary = stage.subject_points()
				reached[state] = {"scenario": scenario["id"], "tick": tick, "sim_tick": stage.screen.sim.tick, "state": row["state"], "phase": row["phase"], "move": row["move"], "frame": stage.frame_name(), "file": relative.path_join(file), "feet": points["feet"], "eye": points["eye"]}
	await stage.close()
	return ticks_log


func _row(stage: Stage, tick: int) -> Dictionary:
	var sim: MatchSimulation = stage.screen.sim
	var fighter: FighterState = sim.fighters[HERO]
	var rival: FighterState = sim.fighters[RIVAL]
	var solver: PoseSolver = stage.subject_view()._solver
	var events: PackedStringArray = []
	for i in sim.event_count:
		var event: CombatEvent = sim.events[i]
		if event.source == HERO or event.target == HERO:
			events.append(CombatEvent.Type.keys()[event.type])
	return {
		"tick": tick,
		"state": FighterState.State.keys()[fighter.state],
		"state_ticks": fighter.state_ticks,
		"phase": FighterState.Phase.keys()[fighter.move_phase],
		"move": String(fighter.move.id) if fighter.move != null else "",
		"dodge": FighterState.DodgeKind.keys()[fighter.dodge_kind],
		"direction": signf(fighter.vx) * fighter.facing,
		"jumps": fighter.jumps_used,
		"events": events,
		"rival": FighterState.State.keys()[rival.state],
		"finisher": Finisher.Kind.keys()[fighter.finisher_kind],
		"rival_finisher": Finisher.Kind.keys()[rival.finisher_kind],
		"tumble": solver.reactions.tumble_left > 0.0,
		"evade_hold": solver.evade_hold_left > 0.0,
	}
