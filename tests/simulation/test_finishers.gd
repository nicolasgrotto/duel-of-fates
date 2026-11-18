extends TestCase


func _duel(first: StringName, second: StringName, rounds: int = 1, finishers: bool = true, fixed: bool = true) -> DuelFixture:
	var rules: MatchRules = MatchRules.new()
	rules.rounds_to_win = rounds
	rules.finishers = finishers
	rules.fixed_finishers = fixed
	var cast: Array[CharacterData] = [DuelFixture.character(first), DuelFixture.character(second)]
	var duel: DuelFixture = DuelFixture.create(rules, null, 7, cast)
	duel.skip_intro()
	return duel


func _technique(duel: DuelFixture, direction: int) -> void:
	duel.intents[0].move_x = direction * duel.fighter(0).facing
	duel.press(0, Intent.Command.SPECIAL)
	duel.step(1)
	duel.intents[0].move_x = 0


func _death(duel: DuelFixture, ticks: int) -> Dictionary:
	duel.step_until(func() -> bool: return duel.count_events(CombatEvent.Type.DEATH) > 0, ticks)
	return {"finisher": duel.fighter(1).finisher_kind, "limb": duel.fighter(1).finisher_limb}


func test_dash_slash_finishes_through_the_opponent_on_the_deciding_ko() -> void:
	var duel: DuelFixture = _duel(&"guardian", &"shadow")
	duel.place(200.0)
	duel.fighter(1).health = 1.0
	_technique(duel, 1)
	var result: Dictionary = _death(duel, 60)
	assert_eq(result["finisher"], Finisher.Kind.DASH_THROUGH)
	assert_eq(result["limb"], MoveData.Limb.NONE, "the cinematic replaces the limb cut")
	assert_gt(duel.fighter(0).x, duel.fighter(1).x, "the cutter stops behind the opponent")
	assert_true(duel.sim.cinematic_ko)


func test_earlier_rounds_keep_the_limb_cut() -> void:
	var duel: DuelFixture = _duel(&"guardian", &"shadow", 2)
	duel.place(200.0)
	duel.fighter(1).health = 1.0
	_technique(duel, 1)
	var result: Dictionary = _death(duel, 60)
	assert_eq(result["finisher"], Finisher.Kind.NONE)
	assert_ne(result["limb"], MoveData.Limb.NONE)
	assert_false(duel.sim.cinematic_ko)


func test_finishers_option_off_means_no_cinematic() -> void:
	var duel: DuelFixture = _duel(&"guardian", &"shadow", 1, false)
	duel.place(200.0)
	duel.fighter(1).health = 1.0
	_technique(duel, 1)
	assert_eq(_death(duel, 60)["finisher"], Finisher.Kind.NONE)


func test_lightning_chars_only_when_its_pulse_kills() -> void:
	var duel: DuelFixture = _duel(&"shadow", &"guardian")
	duel.place(200.0)
	duel.give_power(0, &"lightning")
	duel.fighter(1).health = 1.0
	duel.hold(0, Intent.Command.POWER)
	duel.cast(0)
	duel.hold(0, Intent.Command.POWER)
	assert_eq(_death(duel, 90)["finisher"], Finisher.Kind.CHARRED)


func test_pull_executes_a_weakened_opponent() -> void:
	var duel: DuelFixture = _duel(&"shadow", &"guardian")
	duel.place(200.0)
	var pull: PowerData = duel.give_power(0, &"pull")
	duel.fighter(1).health = pull.execute_below - 1.0
	duel.cast(0)
	assert_eq(_death(duel, 60)["finisher"], Finisher.Kind.PULL_CUT)


func test_pull_does_not_execute_a_healthy_opponent() -> void:
	var duel: DuelFixture = _duel(&"shadow", &"guardian")
	duel.place(200.0)
	var pull: PowerData = duel.give_power(0, &"pull")
	duel.fighter(1).health = pull.execute_below + 20.0
	duel.cast(0)
	duel.step(60)
	assert_eq(duel.count_events(CombatEvent.Type.DEATH), 0)


func test_choke_and_blade_throw_finishers() -> void:
	var choke: DuelFixture = _duel(&"shadow", &"guardian")
	choke.place(120.0)
	choke.give_power(0, &"choke")
	choke.fighter(1).health = 0.5
	choke.hold(0, Intent.Command.POWER)
	choke.cast(0)
	choke.hold(0, Intent.Command.POWER)
	assert_eq(_death(choke, 120)["finisher"], Finisher.Kind.CHOKED)
	var thrown: DuelFixture = _duel(&"guardian", &"shadow")
	thrown.place(250.0)
	thrown.fighter(1).health = 1.0
	_technique(thrown, -1)
	assert_eq(_death(thrown, 120)["finisher"], Finisher.Kind.DIAGONAL)


func test_cinematic_ko_lasts_longer() -> void:
	var duel: DuelFixture = _duel(&"guardian", &"shadow")
	duel.place(200.0)
	duel.fighter(1).health = 1.0
	_technique(duel, 1)
	_death(duel, 60)
	var config: CombatConfig = duel.sim.config
	duel.step(Ticks.from_seconds(config.ko_duration) + 2)
	assert_eq(duel.sim.phase, MatchSimulation.Phase.KO, "the cinematic gets extra time")
	duel.step(Ticks.from_seconds(config.consequences.cinematic_ko_time) + 2)
	assert_ne(duel.sim.phase, MatchSimulation.Phase.KO)


func test_thrown_blade_returns_to_the_thrower_after_the_deciding_ko() -> void:
	var duel: DuelFixture = _duel(&"guardian", &"shadow")
	duel.place(250.0)
	duel.fighter(1).health = 1.0
	_technique(duel, -1)
	_death(duel, 120)
	var returned: bool = duel.step_until(func() -> bool: return not duel.fighter(0).blade_out, 900)
	assert_true(returned, "the blade comes back to the thrower")
	for projectile in duel.sim.projectiles:
		assert_false(projectile.active and projectile.kind == Projectile.Kind.BLADE)


func _heavy(duel: DuelFixture, forward: bool) -> Dictionary:
	duel.place(70.0)
	duel.fighter(1).health = 1.0
	duel.intents[0].move_x = duel.fighter(0).facing if forward else 0
	duel.press(0, Intent.Command.HEAVY)
	duel.step(1)
	duel.intents[0].move_x = 0
	return _death(duel, 120)


func test_deciding_heavy_takes_the_blade_or_executes() -> void:
	var result: Dictionary = _heavy(_duel(&"guardian", &"shadow"), false)
	assert_eq(result["finisher"], Finisher.Kind.TWIN_BLADES)
	assert_eq(result["limb"], MoveData.Limb.NONE)
	assert_eq(_heavy(_duel(&"guardian", &"shadow"), true)["finisher"], Finisher.Kind.EXECUTION)
	for victim in [&"wasp", &"reaper", &"lance"]:
		assert_eq(_heavy(_duel(&"guardian", victim), false)["finisher"], Finisher.Kind.EXECUTION, "no single blade to take from %s" % victim)


func test_colossus_and_reaper_have_their_own_heavy_finisher() -> void:
	for id in [&"bastion", &"forge"]:
		assert_eq(_heavy(_duel(id, &"shadow"), false)["finisher"], Finisher.Kind.OVERHEAD, String(id))
	assert_eq(_heavy(_duel(&"reaper", &"shadow"), false)["finisher"], Finisher.Kind.DOUBLE_ROTATION)


func test_twin_blades_holds_the_knockout_longer() -> void:
	var duel: DuelFixture = _duel(&"guardian", &"shadow")
	_heavy(duel, false)
	assert_true(duel.sim.long_cinematic)
	var config: CombatConfig = duel.sim.config
	assert_eq(duel.sim.cinematic_seconds(), config.consequences.long_cinematic_ko_time)
	duel.step(Ticks.from_seconds(config.ko_duration + config.consequences.cinematic_ko_time) + 2)
	assert_eq(duel.sim.phase, MatchSimulation.Phase.KO, "still playing")
	duel.step(Ticks.from_seconds(config.consequences.long_cinematic_ko_time - config.consequences.cinematic_ko_time) + 2)
	assert_ne(duel.sim.phase, MatchSimulation.Phase.KO)


func test_wasp_closes_the_scissors() -> void:
	assert_eq(_heavy(_duel(&"wasp", &"shadow"), false)["finisher"], Finisher.Kind.SCISSORS)
	assert_eq(_heavy(_duel(&"wasp", &"shadow"), true)["finisher"], Finisher.Kind.SCISSORS)


func test_fencer_forward_heavy_stabs() -> void:
	for id in [&"mirror", &"lance", &"sovereign"]:
		assert_eq(_heavy(_duel(id, &"shadow"), true)["finisher"], Finisher.Kind.STAB, String(id))
		assert_eq(_heavy(_duel(id, &"shadow"), false)["finisher"], Finisher.Kind.TWIN_BLADES, String(id))


func test_heavy_before_the_deciding_round_cuts_a_limb() -> void:
	var result: Dictionary = _heavy(_duel(&"guardian", &"shadow", 2), false)
	assert_eq(result["finisher"], Finisher.Kind.NONE)
	assert_eq(result["limb"], DuelFixture.character(&"guardian").heavy.finisher_limb)


func test_every_heavy_has_a_cinematic_finisher() -> void:
	for id in DuelMode.CAST:
		var data: CharacterData = DuelFixture.character(id)
		assert_ne(data.heavy.cinematic_finisher, Finisher.Kind.NONE, String(id))
		assert_ne(data.forward_heavy.cinematic_finisher, Finisher.Kind.NONE, String(id))


func test_stab_stops_the_lunge_in_front_of_the_victim() -> void:
	var duel: DuelFixture = _duel(&"mirror", &"shadow")
	_heavy(duel, true)
	var gap: float = absf(duel.fighter(0).x - duel.fighter(1).x)
	duel.step(60)
	assert_almost(absf(duel.fighter(0).x - duel.fighter(1).x), gap, 0.5, "the cutter does not slide through the body")
	assert_true(gap >= duel.sim.config.body_width + duel.sim.config.consequences.execution_clearance - 0.01)


func test_heron_whirls_behind_the_opponent() -> void:
	var duel: DuelFixture = _duel(&"heron", &"shadow")
	var result: Dictionary = _heavy(duel, true)
	assert_eq(result["finisher"], Finisher.Kind.WHIRL)
	var killer: FighterState = duel.fighter(0)
	var victim: FighterState = duel.fighter(1)
	assert_gt(killer.x, victim.x, "the heron ends behind the opponent")
	assert_eq(killer.facing, -1, "facing back toward the falling body")
	var gap: float = killer.x - victim.x
	duel.step(60)
	assert_almost(duel.fighter(0).x - duel.fighter(1).x, gap, 0.5)


func test_each_family_offers_exclusive_finishers_that_fit_the_knockout() -> void:
	var seen: Dictionary = {}
	var config: CombatConfig = DuelFixture.CONFIG
	for id in DuelMode.CAST + [&"awakened_shadow", &"sovereign", &"elder", &"foretold", &"foretold_eclipse", &"holster"]:
		var data: CharacterData = DuelFixture.character(id)
		assert_true(data.finisher_pool.finishers.size() >= 3, String(id))
		for kind in data.finisher_pool.kinds():
			var value: int = kind
			assert_true(Finisher.is_staged(kind), String(id))
			seen[kind] = String(data.finisher_pool.resource_path)
			var motion: FinisherMotion = FinisherMotion.for_kind(kind, data.finisher_style)
			assert_true(motion != null, "%s %d" % [id, value])
			var extra: float = config.consequences.long_cinematic_ko_time if Finisher.is_long(kind) else config.consequences.cinematic_ko_time
			var done: float = maxf(motion.end_time(), motion.reaction.fall_at + FighterView.KNEEL_TIME + FighterView.FALL_DURATION)
			assert_lt(done, config.ko_duration + extra, "%s %d fits the knockout" % [id, value])
	assert_eq(seen.size(), 33)


func test_every_character_points_at_the_pool_of_its_family() -> void:
	var ids: Array[StringName] = CharacterRoster.IDS + CharacterRoster.VARIANTS
	ids.append(&"holster")
	assert_eq(ids.size(), 19)
	for id in ids:
		var data: CharacterData = DuelFixture.character(id)
		assert_true(data.finisher_pool != null, String(id))
		assert_eq(data.finisher_pool.id, data.family.id, String(id))
		assert_eq(data.finisher_pool.resource_path, "res://data/finisher_pools/%s.tres" % data.family.id, String(id))


func test_pool_ids_name_existing_finishers() -> void:
	for path in DirAccess.get_files_at("res://data/finisher_pools"):
		var pool: FinisherPool = load("res://data/finisher_pools/%s" % path) as FinisherPool
		for finisher in pool.finishers:
			var kind: Finisher.Kind = Finisher.kind_of(finisher)
			assert_ne(kind, Finisher.Kind.NONE, "%s %s" % [pool.id, finisher])
			assert_eq(Finisher.id_of(kind), finisher)


func test_protagonist_inherits_the_pool_of_the_style() -> void:
	for style in StoryCampaign.CAMPAIGN.styles.size():
		var campaign: StoryCampaign = StoryCampaign.create("Teste", 0, style, 0, 0, 1)
		var source: CharacterData = CharacterRoster.character(StoryCampaign.CAMPAIGN.styles[style].character.id)
		assert_eq(campaign.protagonist().finisher_pool, source.finisher_pool, "style %s" % StoryCampaign.CAMPAIGN.styles[style].id)


func test_unfit_twin_blades_fall_back_to_the_execution() -> void:
	var single: CharacterData = DuelFixture.character(&"shadow")
	var dual: CharacterData = DuelFixture.character(&"wasp")
	assert_eq(Finisher.suited(Finisher.Kind.TWIN_BLADES, single), Finisher.Kind.TWIN_BLADES)
	assert_eq(Finisher.suited(Finisher.Kind.TWIN_BLADES, dual), Finisher.Kind.EXECUTION)
	assert_eq(Finisher.suited(Finisher.Kind.SCISSORS, dual), Finisher.Kind.SCISSORS)
	assert_eq(Finisher.suited(Finisher.Kind.NONE, dual), Finisher.Kind.NONE)


func test_the_fallback_execution_keeps_the_forward_heavy_requirement_of_the_table() -> void:
	var requirements: FinisherRequirements = Finisher.catalog().entry(Finisher.UNFIT_FALLBACK).requirements
	assert_eq(requirements.move_kinds, [MoveData.Kind.FORWARD_HEAVY] as Array[MoveData.Kind])
	assert_true(requirements.victim_weapons.is_empty())
	var guardian: CharacterData = DuelFixture.character(&"guardian")
	assert_eq(guardian.heavy.kind, MoveData.Kind.HEAVY)
	assert_eq(Finisher.suited(guardian.heavy.cinematic_finisher, DuelFixture.character(&"wasp")), Finisher.UNFIT_FALLBACK)


const OLD_STAGED: Array[Finisher.Kind] = [Finisher.Kind.EXECUTION, Finisher.Kind.SCISSORS, Finisher.Kind.STAB, Finisher.Kind.TWIN_BLADES, Finisher.Kind.OVERHEAD, Finisher.Kind.DOUBLE_ROTATION, Finisher.Kind.WHIRL, Finisher.Kind.CROSSED_EXECUTION, Finisher.Kind.PRECISE_SENTENCE, Finisher.Kind.GUARDIAN_DISARM, Finisher.Kind.GUARDIAN_RETURN, Finisher.Kind.GUARDIAN_COUNTER, Finisher.Kind.GUARDIAN_BOW, Finisher.Kind.AGGRESSOR_RISING, Finisher.Kind.AGGRESSOR_THREE, Finisher.Kind.AGGRESSOR_THROAT, Finisher.Kind.COLOSSUS_CRUSH, Finisher.Kind.COLOSSUS_CLEAVE, Finisher.Kind.COLOSSUS_LEG, Finisher.Kind.WASP_REVERSE, Finisher.Kind.WASP_SWARM, Finisher.Kind.WASP_CROSS, Finisher.Kind.WASP_SPIRAL, Finisher.Kind.FENCER_SALUTE, Finisher.Kind.FENCER_TRIPLE, Finisher.Kind.FENCER_LINE, Finisher.Kind.FENCER_HEART, Finisher.Kind.STRIKER_FEINT, Finisher.Kind.STRIKER_ANSWER, Finisher.Kind.STRIKER_BEHIND, Finisher.Kind.STRIKER_DOUBLE, Finisher.Kind.DANCER_LEAP, Finisher.Kind.DANCER_LOW, Finisher.Kind.DANCER_DESCENT, Finisher.Kind.REAPER_WHEEL, Finisher.Kind.REAPER_HOOK, Finisher.Kind.REAPER_X, Finisher.Kind.REAPER_CHEST, Finisher.Kind.VERSATILE_SHOT_CUT, Finisher.Kind.VERSATILE_TWO_SHOTS, Finisher.Kind.VERSATILE_POINT_BLANK, Finisher.Kind.LANCE_SWEEP]
const OLD_BEHIND: Array[Finisher.Kind] = [Finisher.Kind.WHIRL, Finisher.Kind.PRECISE_SENTENCE, Finisher.Kind.GUARDIAN_RETURN, Finisher.Kind.FENCER_LINE, Finisher.Kind.STRIKER_BEHIND, Finisher.Kind.DANCER_LEAP]
const POOL_DIR: String = "res://data/finisher_pools"
const OLD_LONG: Array[Finisher.Kind] = [Finisher.Kind.TWIN_BLADES, Finisher.Kind.CROSSED_EXECUTION, Finisher.Kind.PRECISE_SENTENCE]


func _every_fighter() -> Array[CharacterData]:
	var found: Array[CharacterData] = []
	for id in CharacterRoster.IDS + CharacterRoster.VARIANTS:
		found.append(DuelFixture.character(id))
	found.append(DuelFixture.character(&"holster"))
	return found


func test_catalog_lists_every_finisher_once_by_stable_id() -> void:
	var entries: Array[FinisherEntry] = Finisher.catalog().entries
	assert_eq(entries.size(), Finisher.Kind.size() - 1)
	var previous: String = ""
	for entry in entries:
		assert_ne(entry.kind(), Finisher.Kind.NONE, String(entry.id))
		assert_true(String(entry.id) > previous, "%s sorted and unique" % entry.id)
		assert_true(entry.requirements != null, String(entry.id))
		assert_eq(entry.requirements.approach, FinisherRequirements.Approach.ANY)
		assert_eq(entry.requirements.victim_stance, FinisherRequirements.VictimStance.ANY)
		previous = String(entry.id)
	assert_true(Finisher.catalog().entry(Finisher.Kind.NONE) == null)


func test_staging_in_data_reproduces_the_old_lists() -> void:
	for kind in Finisher.Kind.values():
		var name: String = Finisher.Kind.keys()[kind]
		assert_eq(Finisher.is_staged(kind), OLD_STAGED.has(kind), "%s staged" % name)
		assert_eq(Finisher.passes_behind(kind), OLD_BEHIND.has(kind), "%s behind" % name)
		assert_eq(Finisher.steps_back(kind), kind == Finisher.Kind.CROSSED_EXECUTION, "%s steps back" % name)
		assert_eq(Finisher.is_long(kind), OLD_LONG.has(kind), "%s long" % name)
	assert_eq(Finisher.catalog().staging(Finisher.Kind.DASH_THROUGH), FinisherEntry.Staging.DASH_THROUGH)
	assert_eq(Finisher.staged_kinds(), OLD_STAGED)


func test_requirements_match_the_current_rule_on_every_pair() -> void:
	var fighters: Array[CharacterData] = _every_fighter()
	var checked: int = 0
	for killer in fighters:
		var moves: Array[MoveData] = [killer.heavy, killer.forward_heavy]
		for move in [killer.heavy, killer.forward_heavy]:
			if move != null and move.chained(ChainRoute.Trigger.HEAVY) != null:
				moves.append(move.chained(ChainRoute.Trigger.HEAVY))
		for move in moves:
			if move == null or move.cinematic_finisher == Finisher.Kind.NONE:
				continue
			var options: Array[Finisher.Kind] = [move.cinematic_finisher]
			if move.kind == MoveData.Kind.HEAVY or move.kind == MoveData.Kind.FORWARD_HEAVY:
				options.append_array(killer.finisher_pool.kinds())
			for kind in options:
				var requirements: FinisherRequirements = Finisher.catalog().entry(kind).requirements
				for victim in fighters:
					var label: String = "%s %s on %s" % [killer.id, Finisher.Kind.keys()[kind], victim.id]
					assert_eq(requirements.accepts(killer, victim, move), _rule_before_the_catalog(kind, victim) and _killer_rule(kind, killer), label)
					checked += 1
	assert_gt(float(checked), 2000.0)


func _rule_before_the_catalog(kind: Finisher.Kind, victim: CharacterData) -> bool:
	return kind != Finisher.Kind.TWIN_BLADES or victim.weapon.kind == WeaponData.Kind.SINGLE


func _killer_rule(kind: Finisher.Kind, killer: CharacterData) -> bool:
	return kind != Finisher.Kind.LANCE_SWEEP or killer.weapon.kind == WeaponData.Kind.LANCE


func test_the_victim_check_matches_the_rule_before_the_catalog_for_every_finisher() -> void:
	var fighters: Array[CharacterData] = _every_fighter()
	for kind in Finisher.Kind.values():
		for victim in fighters:
			assert_eq(Finisher.catalog().suits_victim(kind, victim), _rule_before_the_catalog(kind, victim), "%s on %s" % [Finisher.Kind.keys()[kind], victim.id])


func test_every_finisher_of_every_pool_accepts_a_target_of_the_roster() -> void:
	var fighters: Array[CharacterData] = _every_fighter()
	var pools: Dictionary = {}
	for killer in fighters:
		if killer.finisher_pool != null:
			pools[killer.finisher_pool.id] = killer.finisher_pool
	for file in DirAccess.get_files_at(POOL_DIR):
		if file.ends_with(".tres"):
			var pool: FinisherPool = load(POOL_DIR.path_join(file)) as FinisherPool
			assert_true(pools.has(pool.id), "%s has a wielder" % pool.id)
	for id in pools:
		for finisher in pools[id].finishers:
			assert_true(Finisher.catalog().find(finisher) != null, "%s %s in the catalog" % [id, finisher])
			assert_true(_someone_can_receive(fighters, pools[id], finisher), "%s %s" % [id, finisher])


func _someone_can_receive(fighters: Array[CharacterData], pool: FinisherPool, finisher: StringName) -> bool:
	var requirements: FinisherRequirements = Finisher.catalog().find(finisher).requirements
	for killer in fighters:
		if killer.finisher_pool != pool:
			continue
		for move in [killer.heavy, killer.forward_heavy]:
			for victim in fighters:
				if requirements.accepts(killer, victim, move):
					return true
	return false


func test_the_draw_reads_the_requirements_of_the_killer() -> void:
	var duel: DuelFixture = _duel(&"guardian", &"shadow", 1, true, false)
	var killer: FighterState = duel.fighter(0)
	var heavy: MoveData = killer.character.heavy
	killer.character = killer.character.duplicate() as CharacterData
	killer.character.weapon = killer.character.weapon.duplicate() as WeaponData
	killer.character.weapon.kind = WeaponData.Kind.DUAL
	assert_eq(Consequences.family_finisher(duel.sim, killer, duel.fighter(1), heavy, heavy.cinematic_finisher), heavy.cinematic_finisher)


func test_free_hands_come_from_the_weapon() -> void:
	var expected: Dictionary = {&"guardian": 1, &"lance": 1, &"reaper": 1, &"holster": 1, &"lynx": 1, &"ember": 0, &"wasp": 0, &"corsair": 0}
	for id in expected:
		assert_eq(FinisherRequirements.free_hands(DuelFixture.character(id).weapon), expected[id], String(id))


func test_finishers_the_author_removed_stay_out() -> void:
	for name in ["AGGRESSOR_KICK", "COLOSSUS_SHOVE", "DANCER_PIROUETTE", "VERSATILE_BUTT"]:
		assert_false(Finisher.Kind.has(name), name)


func test_the_corsair_holds_the_blaster_up_at_every_finisher_shot() -> void:
	for kind in [Finisher.Kind.VERSATILE_SHOT_CUT, Finisher.Kind.VERSATILE_TWO_SHOTS, Finisher.Kind.VERSATILE_POINT_BLANK, Finisher.Kind.CROSSED_EXECUTION]:
		var motion: FinisherMotion = FinisherMotion.for_kind(kind)
		assert_false(motion.effects.shots.is_empty(), str(kind))
		for shot in motion.effects.shots:
			var key: PoseKey = motion.keys[0]
			for candidate in motion.keys:
				key = candidate
				if candidate.time >= shot:
					break
			assert_true(key.places_off_hand, "%d at %f places the hand" % [kind, shot])
			assert_true(key.off_hand.x > 25.0 and key.off_hand.y < -25.0, "%d at %f aims forward" % [kind, shot])
			assert_true(key.sidearm >= 0.7, "%d at %f raises the weapon" % [kind, shot])


func test_plain_strikes_never_pick_up_a_style_spin() -> void:
	var cases: Dictionary = {
		Finisher.Kind.DANCER_DESCENT: [&"heron"],
		Finisher.Kind.VERSATILE_SHOT_CUT: [&"corsair", &"lynx"],
		Finisher.Kind.VERSATILE_TWO_SHOTS: [&"corsair", &"lynx"],
	}
	for kind in cases:
		for id in cases[kind]:
			var motion: FinisherMotion = FinisherMotion.for_kind(kind, DuelFixture.character(id).finisher_style)
			for key in motion.keys:
				assert_eq(key.turn, 0.0, "%d %s turns" % [kind, id])
				assert_eq(key.twirl, 0.0, "%d %s twirls" % [kind, id])


func test_windups_stay_short_of_a_half_turn_of_the_blade() -> void:
	for kind in [Finisher.Kind.DANCER_DESCENT, Finisher.Kind.VERSATILE_SHOT_CUT]:
		var keys: Array[PoseKey] = FinisherMotion.for_kind(kind).keys
		for index in range(1, keys.size()):
			assert_lt(absf(keys[index].blade_angle - keys[index - 1].blade_angle), 125.0, "%d step %d" % [kind, index])


func test_the_slow_dancer_cuts_swing_through_a_readable_arc() -> void:
	var descent: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.DANCER_DESCENT)
	var low: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.DANCER_LOW)
	assert_gt(descent.reaction.split_at, 0.8)
	assert_lt(descent.reaction.split_at - descent.keys[2].time, 0.3, "the slash itself stays quick")
	assert_gt(float(descent.keys.size()), 6.0)
	for index in range(2, 7):
		assert_gt(descent.keys[index].blade_angle, descent.keys[index - 1].blade_angle - 1.0, "the blade never rises during the descent")
	assert_gt(low.reaction.back_leg_at - low.reaction.front_leg_at, 0.3)


func test_family_finishers_never_restore_a_limb_through_a_split() -> void:
	for kind in Finisher.staged_kinds():
		var motion: FinisherMotion = FinisherMotion.for_kind(kind)
		var reaction: FinisherReaction = motion.reaction
		if reaction.split_at < 0.0 or kind == Finisher.Kind.OVERHEAD:
			continue
		assert_lt(reaction.front_arm_at, 0.0, str(kind))
		assert_lt(reaction.back_arm_at, 0.0, str(kind))
		assert_lt(reaction.front_leg_at, 0.0, str(kind))
		assert_lt(reaction.back_leg_at, 0.0, str(kind))
		assert_lt(reaction.head_at, 0.0, str(kind))


func test_every_new_finisher_has_a_name_in_both_languages() -> void:
	var saved: String = TranslationServer.get_locale()
	for locale in ["pt_BR", "en"]:
		TranslationServer.set_locale(locale)
		for kind in Finisher.staged_kinds():
			if kind < Finisher.Kind.GUARDIAN_DISARM:
				continue
			var key: String = "FINISHER_%s" % Finisher.Kind.keys()[kind]
			assert_ne(TranslationServer.translate(key), key)
	TranslationServer.set_locale(saved)


func test_deciding_heavy_draws_from_the_family_pool_with_variety() -> void:
	var drawn: Dictionary = {}
	for tick_offset in 24:
		var duel: DuelFixture = _duel(&"guardian", &"shadow", 1, true, false)
		duel.step(tick_offset)
		var result: Dictionary = _heavy(duel, false)
		var pool: FinisherPool = DuelFixture.character(&"guardian").finisher_pool
		assert_true(result["finisher"] == Finisher.Kind.TWIN_BLADES or pool.has_kind(result["finisher"]), str(result["finisher"]))
		drawn[result["finisher"]] = true
	assert_gt(float(drawn.size()), 2.0, "the draw varies")


func test_same_seed_and_tick_draw_the_same_finisher() -> void:
	var first: Dictionary = _heavy(_duel(&"wasp", &"shadow", 1, true, false), false)
	var second: Dictionary = _heavy(_duel(&"wasp", &"shadow", 1, true, false), false)
	assert_eq(first["finisher"], second["finisher"])


func test_powers_techniques_and_earlier_rounds_stay_fixed() -> void:
	var earlier: Dictionary = _heavy(_duel(&"guardian", &"shadow", 2, true, false), false)
	assert_eq(earlier["finisher"], Finisher.Kind.NONE)
	var duel: DuelFixture = _duel(&"guardian", &"shadow", 1, true, false)
	var dash: MoveData = load("res://data/techniques/dash_slash.tres")
	assert_eq(Consequences.family_finisher(duel.sim, duel.fighter(0), duel.fighter(1), dash, dash.cinematic_finisher), dash.cinematic_finisher)
	assert_eq(Consequences.family_finisher(duel.sim, duel.fighter(0), duel.fighter(1), null, Finisher.Kind.BLAST), Finisher.Kind.BLAST)


func test_twin_blades_is_never_drawn_against_a_non_single_blade() -> void:
	for tick_offset in 16:
		var duel: DuelFixture = _duel(&"guardian", &"wasp", 1, true, false)
		duel.step(tick_offset)
		assert_ne(_heavy(duel, false)["finisher"], Finisher.Kind.TWIN_BLADES)



func test_the_overhead_execution_is_offered_to_lance_and_staff_only() -> void:
	assert_eq(Finisher.catalog().offered_to(WeaponData.Kind.LANCE), [Finisher.Kind.OVERHEAD] as Array[Finisher.Kind])
	assert_eq(Finisher.catalog().offered_to(WeaponData.Kind.STAFF), [Finisher.Kind.OVERHEAD, Finisher.Kind.WHIRL] as Array[Finisher.Kind])
	assert_true(Finisher.catalog().offered_to(WeaponData.Kind.SINGLE).is_empty())
	for id in [&"lance", &"reaper"]:
		assert_true(_heavy_draws(id).has(Finisher.Kind.OVERHEAD), "%s draws the overhead execution" % id)
	for id in [&"mirror", &"sovereign"]:
		assert_false(_heavy_draws(id).has(Finisher.Kind.OVERHEAD), "%s keeps its fencer draw" % id)


func _heavy_draws(id: StringName, forward: bool = false) -> Dictionary:
	var duel: DuelFixture = _duel(id, &"shadow", 1, true, false)
	var heavy: MoveData = duel.fighter(0).character.forward_heavy if forward else duel.fighter(0).character.heavy
	var drawn: Dictionary = {}
	for seed_value in 32:
		duel.sim.seed_value = seed_value
		drawn[Consequences.family_finisher(duel.sim, duel.fighter(0), duel.fighter(1), heavy, heavy.cinematic_finisher)] = true
	return drawn


func test_the_lance_sweep_is_drawn_only_by_the_lance() -> void:
	assert_true(DuelFixture.character(&"lance").finisher_pool.has_kind(Finisher.Kind.LANCE_SWEEP))
	assert_true(_heavy_draws(&"lance").has(Finisher.Kind.LANCE_SWEEP))
	for id in [&"mirror", &"sovereign"]:
		assert_false(_heavy_draws(id).has(Finisher.Kind.LANCE_SWEEP), "%s cannot sweep without a lance" % id)
	var forward: MoveData = DuelFixture.character(&"lance").forward_heavy
	assert_true(Finisher.catalog().accepts(Finisher.Kind.LANCE_SWEEP, DuelFixture.character(&"lance"), DuelFixture.character(&"shadow"), forward))


func test_the_staff_whirls_on_its_forward_heavy() -> void:
	assert_true(_heavy_draws(&"reaper", true).has(Finisher.Kind.WHIRL))
	assert_false(_heavy_draws(&"reaper").has(Finisher.Kind.WHIRL), "the whirl stays a forward heavy finisher")
	for id in [&"guardian", &"mirror", &"lance"]:
		assert_false(_heavy_draws(id, true).has(Finisher.Kind.WHIRL), "%s keeps its forward heavy draw" % id)
