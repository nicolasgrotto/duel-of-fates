extends TestCase


func _rig() -> FighterRig:
	var data: CharacterData = DuelFixture.SHADOW
	var rig: FighterRig = FighterRig.new()
	rig.build(data, data.costumes[0])
	return rig


func test_prosthetic_limbs_switch_material_and_clear() -> void:
	var rig: FighterRig = _rig()
	rig.set_prosthetic(MoveData.Limb.ARM, true)
	var metal: int = 0
	for key in rig._sprites:
		if rig._sprites[key].material == rig.prosthetic_material:
			metal += 1
			assert_true(String(key).contains("_front:"), "only the lost side turns metal: %s" % key)
	assert_gt(metal, 0)
	rig.clear_prosthetics()
	for key in rig._sprites:
		assert_true(rig._sprites[key].material == rig.shader_material)
	rig.free()


func test_clip_reaches_both_materials() -> void:
	var rig: FighterRig = _rig()
	rig.set_clip(true, Vector2(1.0, 2.0), Vector2.UP)
	assert_true(rig.shader_material.get_shader_parameter(&"clip_enabled"))
	assert_true(rig.prosthetic_material.get_shader_parameter(&"clip_enabled"))
	assert_eq(rig.prosthetic_material.get_shader_parameter(&"clip_normal"), Vector2.UP)
	rig.free()


func test_finisher_kinds_choose_how_the_body_moves() -> void:
	var player: FinisherPlayer = FinisherPlayer.new()
	player.config = load("res://data/balance/effects_config.tres")
	for kind in [Finisher.Kind.DASH_THROUGH, Finisher.Kind.WAIST, Finisher.Kind.VERTICAL, Finisher.Kind.DIAGONAL, Finisher.Kind.PULL_CUT]:
		player.kind = kind
		assert_true(player.is_split(), "kind %d splits the body" % kind)
		assert_true(player.moves_body())
	player.kind = Finisher.Kind.BLAST
	assert_false(player.is_split())
	assert_true(player.moves_body())
	player.kind = Finisher.Kind.CHARRED
	assert_false(player.moves_body())
	assert_gt(player.fall_delay(), 0.0, "the x-ray plays before the charred body falls")
	player.free()


func test_x_cut_is_a_split_and_reaches_the_second_clip() -> void:
	var player: FinisherPlayer = FinisherPlayer.new()
	player.config = load("res://data/balance/effects_config.tres")
	player.kind = Finisher.Kind.X_CUT
	assert_true(player.is_split())
	player.free()
	var rig: FighterRig = _rig()
	rig.set_second_clip(true, Vector2(1.0, 2.0), Vector2.UP)
	assert_true(rig.shader_material.get_shader_parameter(&"clip2_enabled"))
	assert_eq(rig.prosthetic_material.get_shader_parameter(&"clip2_normal"), Vector2.UP)
	rig.free()
	assert_eq(FinisherMotion.for_kind(Finisher.Kind.REAPER_X).reaction.split_as, Finisher.Kind.X_CUT)


func test_cleared_finisher_stops_drawing_the_cut() -> void:
	var player: FinisherPlayer = FinisherPlayer.new()
	player.rig = _rig()
	player.kind = Finisher.Kind.WAIST
	player.clear()
	assert_false(player.is_split(), "the queued player no longer draws the freed half")
	player.rig.free()


func test_rig_keeps_every_severed_part() -> void:
	var rig: FighterRig = _rig()
	rig.sever(MoveData.Limb.ARM, true)
	rig.sever(MoveData.Limb.ARM, false)
	rig.sever(MoveData.Limb.HEAD, true)
	assert_true(rig.lost_main_hand())
	for key in rig._sprites:
		var name: String = String(key)
		if name.begins_with("forearm_") or name.begins_with("hand_") or name.begins_with("head:"):
			assert_false(rig._sprites[key].visible, "%s stays hidden after later cuts" % name)
	rig.restore()
	assert_false(rig.lost_main_hand())
	rig.free()


func test_staged_kinds_play_their_motion_and_fall_forward() -> void:
	var player: FinisherPlayer = FinisherPlayer.new()
	player.config = load("res://data/balance/effects_config.tres")
	for kind in Finisher.staged_kinds():
		var motion: FinisherMotion = FinisherMotion.for_kind(kind)
		assert_true(motion != null and not motion.keys.is_empty(), "kind %d has a motion" % kind)
		player.kind = kind
		player._motion = motion
		var leg_only: bool = motion.reaction.head_at < 0.0 and (motion.reaction.front_leg_at >= 0.0 or motion.reaction.back_leg_at >= 0.0)
		var expected: MoveData.Limb = MoveData.Limb.NONE if motion.reaction.fall_backward else MoveData.Limb.LEG if leg_only else MoveData.Limb.HEAD
		assert_eq(player.fall_limb(), expected, "kind %d falls the way its reaction says" % kind)
		assert_eq(player.fall_delay(), motion.reaction.fall_at)
		for key_index in range(1, motion.keys.size()):
			assert_gt(motion.keys[key_index].time, motion.keys[key_index - 1].time, "kind %d keys in order" % kind)
	player.free()


func test_twin_blades_keep_their_stages_apart() -> void:
	var motion: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.TWIN_BLADES)
	var reaction: FinisherReaction = motion.reaction
	assert_true(reaction.drops_hilt)
	assert_lt(reaction.front_arm_at, reaction.back_arm_at, "two separate cuts")
	assert_lt(reaction.back_arm_at, motion.pull_at)
	assert_lt(motion.pull_at, motion.catch_at, "the hilt flies before it is caught")
	assert_lt(motion.catch_at, reaction.head_at)
	assert_lt(reaction.head_at, reaction.kneel_at, "the body stands a moment after the cut")
	assert_lt(reaction.head_at, motion.release_at)
	assert_true(motion.effects.streaks_both)


func _motion_pose(id: StringName, kind: Finisher.Kind, at: float) -> RigPose:
	var data: CharacterData = DuelFixture.character(id)
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, data, DuelFixture.CONFIG)
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	solver.start_motion(FinisherMotion.for_kind(kind))
	var pose: RigPose = RigPose.new()
	while solver.motion_time >= 0.0 and solver.motion_time < at:
		solver.advance(Ticks.DELTA)
	solver.solve(fighter, fighter, pose)
	return pose


func test_execution_swing_ends_level_at_the_neck() -> void:
	var motion: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.EXECUTION)
	var pose: RigPose = _motion_pose(&"guardian", Finisher.Kind.EXECUTION, motion.reaction.head_at)
	assert_lt(absf(wrapf(pose.blade_angle, -180.0, 180.0)), 25.0, "blade level at the cut")
	assert_gt(ArmGeometry.to_body(pose.grip, pose).x, 20.0, "hand forward at the cut")


func test_scissors_and_twin_blades_close_in_an_x() -> void:
	for case in [[&"wasp", Finisher.Kind.SCISSORS], [&"guardian", Finisher.Kind.TWIN_BLADES]]:
		var motion: FinisherMotion = FinisherMotion.for_kind(case[1])
		var pose: RigPose = _motion_pose(case[0], case[1], motion.reaction.head_at)
		assert_gt(wrapf(pose.blade_angle, -180.0, 180.0), 5.0, "%s high blade comes down to the neck" % case[0])
		assert_lt(wrapf(pose.off_blade_angle, -180.0, 180.0), -5.0, "%s low blade comes up to the neck" % case[0])
		assert_eq(pose.hand_spacing, 0.0, "%s hands apart" % case[0])


func test_twin_blades_reach_out_with_an_open_hand_to_pull() -> void:
	var motion: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.TWIN_BLADES)
	var pose: RigPose = _motion_pose(&"guardian", Finisher.Kind.TWIN_BLADES, (motion.pull_at + motion.catch_at) * 0.5)
	assert_true(pose.open_hand)
	assert_gt(ArmGeometry.to_body(pose.off_hand, pose).x, 15.0, "free hand stretched toward the hilt")


func test_stab_holds_the_blade_level_through_the_chest() -> void:
	var pose: RigPose = _motion_pose(&"mirror", Finisher.Kind.STAB, 0.4)
	assert_lt(absf(wrapf(pose.blade_angle, -180.0, 180.0)), 10.0)
	assert_gt(ArmGeometry.to_body(pose.grip, pose).x, 10.0)


func test_motion_ends_and_hands_back_the_guard() -> void:
	var data: CharacterData = DuelFixture.character(&"guardian")
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	var motion: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.TWIN_BLADES)
	solver.start_motion(motion)
	for tick in Ticks.from_seconds(motion.end_time()) + 2:
		solver.advance(Ticks.DELTA)
	assert_eq(solver.motion_time, -1.0)
	assert_true(solver.motion == null)


func test_every_finisher_keeps_its_layers_and_known_sounds() -> void:
	var bank: Resource = load("res://data/audio/sound_bank.tres")
	for kind in Finisher.staged_kinds():
		var motion: FinisherMotion = FinisherMotion.for_kind(kind)
		assert_true(motion.reaction != null and motion.effects != null, "kind %d has reaction and effects" % kind)
		assert_false(motion.cues.is_empty(), "kind %d has sound cues" % kind)
		for cue in motion.cues:
			assert_true(bank.sounds.has(cue.sound), "kind %d cue %s exists" % [kind, cue.sound])


func test_styles_change_tempo_and_pose_without_touching_the_base() -> void:
	var base: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.TWIN_BLADES)
	var head_at: float = base.reaction.head_at
	var elder: FinisherStyle = DuelFixture.character(&"elder").finisher_style
	var shadow: FinisherStyle = DuelFixture.character(&"awakened_shadow").finisher_style
	var slow: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.TWIN_BLADES, elder)
	var fast: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.TWIN_BLADES, shadow)
	assert_gt(slow.reaction.head_at, head_at, "the elder is slower")
	assert_lt(fast.reaction.head_at, head_at, "the awakened shadow is faster")
	assert_eq(base.reaction.head_at, head_at, "the shared motion is untouched")
	assert_almost(slow.catch_at / base.catch_at, elder.tempo, 0.001, "attacker and victim stay in step")
	assert_almost(slow.effects.streaks[0], slow.reaction.head_at, 0.001)
	var heron: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.TWIN_BLADES, DuelFixture.character(&"heron").finisher_style)
	var accented: int = 0
	for key in heron.keys:
		if key.accent:
			accented += 1
			assert_ne(key.turn, 0.0, "the heron turns into the accent pose")
	assert_gt(accented, 0)


func test_styled_finishers_fit_inside_the_knockout() -> void:
	var config: CombatConfig = DuelFixture.CONFIG
	for id in DuelMode.CAST + [&"awakened_shadow", &"sovereign", &"elder", &"foretold", &"foretold_eclipse"]:
		var data: CharacterData = DuelFixture.character(id)
		for move in [data.heavy, data.forward_heavy]:
			if not Finisher.is_staged(move.cinematic_finisher):
				continue
			var motion: FinisherMotion = FinisherMotion.for_kind(move.cinematic_finisher, data.finisher_style)
			var extra: float = config.consequences.long_cinematic_ko_time if Finisher.is_long(move.cinematic_finisher) else config.consequences.cinematic_ko_time
			var done: float = maxf(motion.end_time(), motion.reaction.fall_at + FighterView.KNEEL_TIME + FighterView.FALL_DURATION)
			assert_lt(done, config.ko_duration + extra, "%s %s fits the knockout" % [id, move.id])


func test_whirl_travels_behind_with_a_spin() -> void:
	var motion: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.WHIRL)
	assert_true(motion.travels())
	assert_eq(motion.effects.streaks.size(), 3, "low slash, horizontal strike and upward finish")
	assert_lt(motion.travel_to, motion.reaction.head_at, "the strike comes from behind")
	var turning: int = 0
	for key in motion.keys:
		if key.turn != 0.0:
			turning += 1
	assert_gt(turning, 0)


func test_pulled_half_comes_to_rest_after_landing() -> void:
	var player: FinisherPlayer = FinisherPlayer.new()
	player.config = load("res://data/balance/effects_config.tres")
	player.slide = 1.0
	var pivot: Vector2 = Vector2(0.0, -60.0)
	var early: Vector2 = player._fling(pivot, 1.0).origin
	var late: Vector2 = player._fling(pivot, 30.0).origin
	assert_almost(late.x, early.x, 0.01, "the half stops sliding once it lands")
	assert_lt(absf(late.x), player.config.finisher_fling_speed.x, "it lands close to the cut")
	player.free()


func _finisher_view() -> FighterView:
	var fixture: DuelFixture = DuelFixture.create(MatchRules.new(), null, 7, [DuelFixture.SHADOW, DuelFixture.GUARDIAN])
	var view: FighterView = FighterView.new()
	view.fighter = fixture.fighter(0)
	view.opponent = fixture.fighter(1)
	view.runner = TickRunner.new()
	view.runner.sim = fixture.sim
	view.effects = load("res://data/balance/effects_config.tres")
	view.costume = view.fighter.character.costumes[0]
	view.rig = FighterRig.new()
	view.add_child(view.rig)
	view.rig.build(view.fighter.character, view.costume)
	return view


func _guard_pose(view: FighterView) -> RigPose:
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(view.fighter.character, view.fighter.character.art)
	var pose: RigPose = RigPose.new()
	solver.solve(view.fighter, view.opponent, pose)
	return pose


func _assert_same_composition(piece: FighterRig, rig: FighterRig, label: String) -> void:
	assert_eq(piece._cuts, rig._cuts, label)
	assert_eq(piece.body_category, rig.body_category, label)
	assert_eq(piece.drawn_body_shown(), rig.drawn_body_shown(), label)
	assert_eq(piece._drawn.current, rig._drawn.current, label)
	assert_eq(piece._drawn.blocked, rig._drawn.blocked, label)
	assert_eq(piece._wound, rig._wound, label)
	assert_eq(piece.visible_parts, rig.visible_parts, label)
	for key in rig._sprites:
		var mine: Sprite2D = piece._sprites[key]
		var theirs: Sprite2D = rig._sprites[key]
		assert_eq(mine.visible, theirs.visible, "%s %s" % [label, key])
		assert_eq(mine.has_meta(FighterRig.SEVERED), theirs.has_meta(FighterRig.SEVERED), "%s %s" % [label, key])
		assert_eq(mine.material == piece.prosthetic_material, theirs.material == rig.prosthetic_material, "%s %s" % [label, key])
	for index in rig._cloths.size():
		assert_eq(piece._cloths[index].visible, rig._cloths[index].visible, label)
		assert_almost(piece._cloths[index].painted_fraction, rig._cloths[index].painted_fraction)


func test_finisher_copies_inherit_the_composition_of_the_main_rig() -> void:
	for kind in [Finisher.Kind.WAIST, Finisher.Kind.X_CUT]:
		var view: FighterView = _finisher_view()
		var rig: FighterRig = view.rig
		var pose: RigPose = _guard_pose(view)
		rig.body_category = &"guard"
		for tick in 4:
			rig.apply(pose, 1, 1.0 / 60.0)
		assert_true(rig.drawn_body_shown(), "the shadow shows its frame in guard")
		rig.sever(MoveData.Limb.ARM, false)
		rig.set_wound(FighterState.Wound.LEG)
		rig.set_prosthetic(MoveData.Limb.LEG, false)
		rig.apply(pose, 1, 1.0 / 60.0)
		assert_true(rig.drawn_body_shown(), "an arm cut keeps the frame")
		var player: FinisherPlayer = FinisherPlayer.new()
		view.add_child(player)
		player.start(view, kind, view.fighter.x + 40.0)
		var pieces: Array[FighterRig] = [player.half]
		pieces.append_array(player.sides)
		for piece in pieces:
			_assert_same_composition(piece, rig, "kind %d at the start" % kind)
		rig.body_category = &"hit"
		player.update(1.0 / 60.0, pose, 1)
		rig.apply(pose, 1, 1.0 / 60.0)
		for piece in pieces:
			assert_eq(piece.body_category, rig.body_category, "kind %d follows the category" % kind)
		view.runner.free()
		view.free()


func _contact(type: CombatEvent.Type, source: int, heavy: bool) -> CombatEvent:
	var event: CombatEvent = CombatEvent.new()
	event.type = type
	event.source = source
	event.target = 1 - source
	event.heavy = heavy
	return event


func test_only_a_heavy_contact_pushes_the_attacker_back_in_presentation() -> void:
	var view: FighterView = _finisher_view()
	view.blade = BladeView.new()
	view.add_child(view.blade)
	view._solver.setup(view.fighter.character, view.fighter.character.art)
	var x: float = view.fighter.x
	for type in [CombatEvent.Type.HIT, CombatEvent.Type.BLOCK]:
		view._recoil_age = -1.0
		view.on_event(_contact(type, 1, true))
		assert_eq(view._recoil_age, -1.0, "the defender does not recoil")
		view.on_event(_contact(type, 0, false))
		assert_eq(view._recoil_age, -1.0, "a light contact does not recoil")
		view.on_event(_contact(type, 0, true))
		assert_eq(view._recoil_age, 0.0, "a heavy contact recoils the attacker")
	view.on_event(_contact(CombatEvent.Type.CLASH, 0, true))
	assert_eq(view.fighter.x, x, "the simulation position never moves")
	var duration: float = view.effects.attacker_recoil_time
	var distance: float = view.effects.attacker_recoil
	assert_eq(FighterView.recoil_offset(0.0, duration, distance), 0.0)
	assert_almost(FighterView.recoil_offset(duration * 0.5, duration, distance), distance)
	assert_eq(FighterView.recoil_offset(duration, duration, distance), 0.0)
	assert_eq(FighterView.recoil_offset(-1.0, duration, distance), 0.0)
	view.runner.free()
	view.free()


func test_the_runner_scale_is_the_time_scale_times_the_slow_motion() -> void:
	var runner: TickRunner = TickRunner.new()
	assert_almost(runner.effective_scale(), 1.0)
	runner.time_scale = 0.45
	assert_almost(runner.effective_scale(), 0.45)
	runner.time_scale = 1.0
	runner.slow_motion(0.3, 0.8)
	assert_almost(runner.effective_scale(), 0.3)
	runner.time_scale = 0.5
	assert_almost(runner.effective_scale(), 0.15)
	runner.allows_slow_motion = false
	runner._slow_left = 0.0
	runner.slow_motion(0.3, 0.8)
	assert_almost(runner.effective_scale(), 0.5)
	assert_almost(FighterView.presentation_delta(0.1, runner), 0.05)
	assert_almost(FighterView.presentation_delta(0.1, null), 0.1)
	runner.free()


func _duel_views(show_finishers: bool) -> Array:
	var fixture: DuelFixture = DuelFixture.create(MatchRules.new(), null, 7, [DuelFixture.GUARDIAN, DuelFixture.SHADOW])
	var runner: TickRunner = TickRunner.new()
	runner.sim = fixture.sim
	var root: Node2D = Node2D.new()
	var views: Array[FighterView] = []
	for index in 2:
		var view: FighterView = FighterView.new()
		view.show_finishers = show_finishers
		root.add_child(view)
		var state: FighterState = fixture.fighter(index)
		view.setup(state, fixture.fighter(1 - index), runner, load("res://data/balance/effects_config.tres"), root, state.character.costumes[0], false)
		views.append(view)
	views[0].rival = views[1]
	views[1].rival = views[0]
	return [root, runner, views]


func _death(kind: Finisher.Kind) -> CombatEvent:
	var event: CombatEvent = CombatEvent.new()
	event.type = CombatEvent.Type.DEATH
	event.source = 0
	event.target = 1
	event.finisher = kind
	event.heavy = true
	return event


func test_killer_and_victim_share_the_choreography_clock() -> void:
	for scale in [1.0, 0.3, 0.45]:
		var parts: Array = _duel_views(true)
		var runner: TickRunner = parts[1]
		var views: Array[FighterView] = parts[2]
		runner.time_scale = scale
		var event: CombatEvent = _death(Finisher.Kind.GUARDIAN_RETURN)
		for view in views:
			view.on_event(event)
		assert_true(views[1]._finisher != null and views[0]._cutter != null, "both sides play the finisher")
		for frame in 30:
			for view in views:
				view._process(1.0 / 60.0)
			assert_almost(views[1]._finisher.age, views[0]._cutter_time, 0.0001, "scale %.2f frame %d" % [scale, frame])
		assert_almost(views[1]._finisher.age, 30.0 / 60.0 * scale, 0.0001, "the choreography runs at the runner scale")
		runner.free()
		parts[0].free()


func test_a_new_round_clears_the_finisher_and_switching_finishers_off_only_hides_the_drawing() -> void:
	var parts: Array = _duel_views(true)
	var views: Array[FighterView] = parts[2]
	views[1].on_event(_death(Finisher.Kind.WAIST))
	assert_true(views[1]._finisher != null and views[1]._finisher.is_split())
	var round_started: CombatEvent = CombatEvent.new()
	round_started.type = CombatEvent.Type.ROUND_STARTED
	views[1].on_event(round_started)
	assert_true(views[1]._finisher == null, "the endless round restart clears the finisher")
	parts[1].free()
	parts[0].free()
	var hidden: Array = _duel_views(false)
	var quiet: Array[FighterView] = hidden[2]
	var x: float = quiet[1].fighter.x
	for view in quiet:
		view.on_event(_death(Finisher.Kind.WAIST))
	assert_true(quiet[1]._finisher == null, "no finisher drawing")
	assert_true(quiet[0]._cutter == null, "no cutter choreography")
	assert_true(quiet[1]._death_time >= 0.0, "the victim still dies")
	assert_eq(quiet[1].fighter.x, x)
	hidden[1].free()
	hidden[0].free()


func _choreography_end(motion: FinisherMotion) -> float:
	var end: float = 0.0
	for key in motion.keys:
		end = maxf(end, key.time)
	for at in [motion.travel_to, motion.pull_at, motion.catch_at, motion.release_at, motion.extinguish_at]:
		end = maxf(end, at)
	for cue in motion.cues:
		end = maxf(end, cue.time)
	for field in [&"front_arm_at", &"back_arm_at", &"front_leg_at", &"back_leg_at", &"kneel_at", &"head_at", &"split_at", &"fall_at", &"turn_at"]:
		end = maxf(end, float(motion.reaction.get(field)))
	return end


func test_the_replay_tail_holds_every_choreography_on_the_scaled_clock() -> void:
	var config: CombatConfig = load("res://data/balance/combat_config.tres")
	var catalog: FinisherCatalog = load("res://data/finishers/catalog.tres")
	for kind in Finisher.Kind.values():
		var motion: FinisherMotion = FinisherMotion.for_kind(kind)
		if motion == null:
			continue
		var tail: float = config.consequences.long_replay_tail if catalog.long_ko(kind) else config.replay_tail
		assert_true(_choreography_end(motion) <= tail, "%s ends at %.2f, tail %.2f" % [Finisher.Kind.keys()[kind], _choreography_end(motion), tail])


func test_the_staff_lifts_the_overhead_execution_level_with_the_same_timing() -> void:
	var base: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.OVERHEAD)
	var staff: FinisherMotion = FinisherMotion.for_kind(Finisher.Kind.OVERHEAD, null, WeaponData.Kind.STAFF)
	assert_ne(staff, base)
	assert_eq(FinisherMotion.for_kind(Finisher.Kind.OVERHEAD, null, WeaponData.Kind.LANCE), base, "the lance keeps the shared staging")
	assert_eq(staff.keys.size(), base.keys.size())
	for index in base.keys.size():
		assert_almost(staff.keys[index].time, base.keys[index].time, 0.0001)
	assert_almost(staff.reaction.split_at, base.reaction.split_at, 0.0001)
	for index in [1, 2]:
		assert_lt(absf(wrapf(staff.keys[index].blade_angle, -180.0, 180.0)), 30.0, "both blades stay above the head")
