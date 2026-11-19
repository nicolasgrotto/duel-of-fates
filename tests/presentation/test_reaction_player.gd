extends TestCase

const FAMILIES_ROOT: String = "res://data/families"
const DEFAULT_SET: ReactionSet = preload("res://data/reactions/sets/default.tres")
const CATEGORIES: Array[StringName] = [&"blade", &"shove", &"parry_recoil", &"guard_break", &"held", &"clash", &"force", &"force_toward", &"blunt", &"blunt_low", &"tumble", &"cold", &"shock"]
const EXIT_TICKS: int = 6
const TICKS: int = 600


func _solver(id: StringName) -> PoseSolver:
	var data: CharacterData = CharacterRoster.character(id)
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	return solver


func _fighter(id: StringName) -> FighterState:
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, CharacterRoster.character(id), DuelFixture.CONFIG)
	return fighter


func test_default_set_has_a_clip_for_every_category() -> void:
	for category in CATEGORIES:
		assert_true(DEFAULT_SET.clips.has(category), String(category))


func test_every_family_points_to_a_reaction_set() -> void:
	for file in DirAccess.get_files_at(FAMILIES_ROOT):
		if file.ends_with(".tres"):
			var family: MotionFamily = load(FAMILIES_ROOT.path_join(file))
			assert_true(family.reactions is ReactionSet, file)


func test_family_set_falls_back_to_the_default_clip() -> void:
	var solver: PoseSolver = _solver(&"bastion")
	assert_true(solver.reactions.profiled)
	assert_eq(solver.reactions.clip_for(&"blade"), DEFAULT_SET.clips[&"blade"])


func test_without_a_family_set_the_player_is_neutral() -> void:
	var data: CharacterData = CharacterRoster.character(&"guardian").duplicate()
	data.family = data.family.duplicate()
	data.family.reactions = null
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	assert_false(solver.reactions.profiled)
	assert_eq(solver.reactions.reactions, DEFAULT_SET)


func test_reaction_ends_with_the_state() -> void:
	var solver: PoseSolver = _solver(&"guardian")
	var fighter: FighterState = _fighter(&"guardian")
	var guard: RigPose = RigPose.new()
	fighter.state = FighterState.State.IDLE
	solver.solve(fighter, fighter, guard)
	solver.reactions.take_hit(true, null, false)
	fighter.state = FighterState.State.HIT
	var struck: RigPose = RigPose.new()
	solver.solve(fighter, fighter, struck)
	assert_ne(struck.torso_angle, guard.torso_angle, "the hit moves the body")
	fighter.state = FighterState.State.IDLE
	var after: RigPose = RigPose.new()
	solver.solve(fighter, fighter, after)
	assert_eq(after.torso_angle, guard.torso_angle, "no reaction left once the state is over")


func test_clash_rebound_lasts_the_clip_time() -> void:
	var solver: PoseSolver = _solver(&"guardian")
	solver.reactions.start_clash()
	var clip: ReactionClip = DEFAULT_SET.clips[&"clash"]
	var ticks: int = 0
	while solver.reactions.recoiling() and ticks < 100:
		solver.advance(1.0 / 60.0)
		ticks += 1
	assert_lt(absf(ticks - clip.duration * 60.0), float(EXIT_TICKS))


func test_no_objects_are_created_per_tick() -> void:
	var solver: PoseSolver = _solver(&"guardian")
	var fighter: FighterState = _fighter(&"guardian")
	var pose: RigPose = RigPose.new()
	var states: Array[FighterState.State] = [FighterState.State.HIT, FighterState.State.STAGGERED, FighterState.State.STUNNED, FighterState.State.HELD]
	fighter.held_by_choke = true
	solver.reactions.take_hit(true, null, true)
	solver.reactions.guard_broken()
	solver.reactions.start_tumble()
	solver.reactions.start_clash()
	solver.solve(fighter, fighter, pose)
	var before: float = Performance.get_monitor(Performance.OBJECT_COUNT)
	for tick in TICKS:
		fighter.state = states[tick % states.size()]
		fighter.state_ticks = tick
		solver.solve(fighter, fighter, pose)
		solver.advance(1.0 / 60.0)
	assert_eq(Performance.get_monitor(Performance.OBJECT_COUNT), before)


func _reading(id: StringName) -> ImpactReading:
	var reading: ImpactReading = ImpactReading.new()
	reading.kind = load("res://data/impacts/%s.tres" % id)
	reading.sustained = reading.kind.sustained
	return reading


func _shock_run(solver: PoseSolver, fighter: FighterState, ticks: int, pulse_every: int) -> Array[float]:
	var leans: Array[float] = []
	var pose: RigPose = RigPose.new()
	fighter.state = FighterState.State.HIT
	for tick in ticks:
		if tick % pulse_every == 0:
			solver.reactions.read(_reading(&"shock"))
			fighter.state_ticks = 0
		solver.solve(fighter, fighter, pose)
		leans.append(rad_to_deg(pose.torso_angle))
		solver.advance(1.0 / 60.0)
		fighter.state_ticks += 1
	return leans


func test_shock_holds_through_pulses_without_restarting() -> void:
	var leans: Array[float] = _shock_run(_solver(&"guardian"), _fighter(&"guardian"), 60, 6)
	for tick in range(5, leans.size()):
		assert_lt(absf(leans[tick] - leans[tick - 1]), 8.0, "tick %d" % tick)


func test_shock_reaches_its_pose_within_four_ticks() -> void:
	var solver: PoseSolver = _solver(&"guardian")
	_shock_run(solver, _fighter(&"guardian"), 4, 6)
	assert_true(solver.reactions.shock_time >= DEFAULT_SET.clips[&"shock"].entry)


func test_shock_lets_go_within_six_ticks() -> void:
	var solver: PoseSolver = _solver(&"guardian")
	var fighter: FighterState = _fighter(&"guardian")
	_shock_run(solver, fighter, 30, 6)
	fighter.state = FighterState.State.IDLE
	var pose: RigPose = RigPose.new()
	var ticks: int = 0
	solver.solve(fighter, fighter, pose)
	while solver.reactions.releasing() and ticks < 30:
		solver.advance(1.0 / 60.0)
		solver.solve(fighter, fighter, pose)
		ticks += 1
	assert_true(ticks <= EXIT_TICKS, "released in %d ticks" % ticks)


func test_blade_hit_after_a_shock_uses_the_blade_jolt() -> void:
	var solver: PoseSolver = _solver(&"guardian")
	var fighter: FighterState = _fighter(&"guardian")
	_shock_run(solver, fighter, 10, 6)
	solver.reactions.read(_reading(&"blade"))
	assert_false(solver.reactions.shocked(fighter))


func test_reduced_effects_quiet_the_shock_tremor() -> void:
	var full: PoseSolver = _solver(&"guardian")
	var quiet: PoseSolver = _solver(&"guardian")
	quiet.reactions.tremor_scale = 0.25
	var full_grips: Array[float] = []
	var quiet_grips: Array[float] = []
	for solver in [full, quiet]:
		var fighter: FighterState = _fighter(&"guardian")
		fighter.state = FighterState.State.HIT
		solver.reactions.read(_reading(&"shock"))
		var pose: RigPose = RigPose.new()
		for tick in 20:
			solver.solve(fighter, fighter, pose)
			(full_grips if solver == full else quiet_grips).append(pose.grip.y)
			solver.advance(1.0 / 60.0)
	var full_range: float = full_grips.max() - full_grips.min()
	var quiet_range: float = quiet_grips.max() - quiet_grips.min()
	assert_lt(quiet_range, full_range)


func _posed_lean(id: StringName, toward: bool, low: bool, stun_seconds: float) -> float:
	var solver: PoseSolver = _solver(&"guardian")
	var fighter: FighterState = _fighter(&"guardian")
	var reading: ImpactReading = _reading(id)
	reading.toward = toward
	reading.low = low
	solver.reactions.read(reading)
	fighter.state = FighterState.State.STAGGERED
	fighter.stun_ticks = Ticks.from_seconds(stun_seconds)
	var pose: RigPose = RigPose.new()
	for tick in 6:
		solver.solve(fighter, fighter, pose)
		solver.advance(1.0 / 60.0)
	return rad_to_deg(pose.torso_angle)


func test_force_carries_the_body_away_and_pull_toward() -> void:
	assert_lt(_posed_lean(&"force", false, false, 0.5), -10.0)
	assert_gt(_posed_lean(&"force", true, false, 0.5), 10.0)


func test_blunt_folds_the_body_forward() -> void:
	assert_gt(_posed_lean(&"blunt", false, false, 0.5), 15.0)


func test_struck_pose_is_back_to_guard_when_the_stagger_ends() -> void:
	var guard: float = _posed_lean(&"blunt", false, false, 0.0)
	var solver: PoseSolver = _solver(&"guardian")
	var fighter: FighterState = _fighter(&"guardian")
	fighter.state = FighterState.State.IDLE
	var pose: RigPose = RigPose.new()
	solver.solve(fighter, fighter, pose)
	assert_almost(guard, rad_to_deg(pose.torso_angle), 0.5)


func test_tumble_waits_for_the_force_clip() -> void:
	var solver: PoseSolver = _solver(&"bastion")
	var fighter: FighterState = _fighter(&"bastion")
	solver.reactions.read(_reading(&"force"))
	solver.reactions.start_tumble()
	var start: float = solver.reactions.tumble_left
	fighter.state = FighterState.State.STAGGERED
	fighter.stun_ticks = 30
	var pose: RigPose = RigPose.new()
	for tick in 10:
		solver.solve(fighter, fighter, pose)
		solver.advance(1.0 / 60.0)
	assert_eq(solver.reactions.tumble_left, start)
	fighter.state = FighterState.State.IDLE
	solver.solve(fighter, fighter, pose)
	solver.advance(1.0 / 60.0)
	assert_lt(solver.reactions.tumble_left, start)


func test_fencers_keep_the_blade_line_when_struck() -> void:
	var solver: PoseSolver = _solver(&"mirror")
	assert_true(solver.reactions.clip_for(&"blunt").holds_guard)
	assert_false(_solver(&"guardian").reactions.clip_for(&"blunt").holds_guard)


func test_freeze_locks_but_extraction_is_posed() -> void:
	var solver: PoseSolver = _solver(&"guardian")
	var fighter: FighterState = _fighter(&"guardian")
	fighter.state = FighterState.State.HELD
	fighter.held_by_choke = false
	solver.reactions.read(_reading(&"cold"))
	assert_true(solver.reactions.frozen(fighter))
	solver.reactions.read(_reading(&"held"))
	assert_false(solver.reactions.frozen(fighter))
	assert_true(solver.reactions.suspended(fighter))


func _overlay_run(id: StringName, setup: Callable) -> Array[RigPose]:
	var solver: PoseSolver = _solver(&"guardian")
	var fighter: FighterState = _fighter(&"guardian")
	var opponent: FighterState = _fighter(&"shadow")
	fighter.state = FighterState.State.IDLE
	setup.call(fighter, opponent)
	var plain: RigPose = RigPose.new()
	solver.solve(fighter, FighterState.new(), plain)
	if id != &"":
		solver.reactions.read(_reading(id))
	var layered: RigPose = RigPose.new()
	for tick in 40:
		solver.advance(1.0 / 60.0)
		solver.solve(fighter, opponent, layered)
	return [plain, layered]


func test_mind_overlay_moves_the_head_but_not_the_blade() -> void:
	var poses: Array[RigPose] = _overlay_run(&"mind", func(fighter: FighterState, _opponent: FighterState) -> void: fighter.twisted_ticks = 120)
	assert_ne(poses[1].head_angle, poses[0].head_angle)
	assert_almost(poses[1].blade_angle, poses[0].blade_angle, 6.0)


func test_drain_overlay_lowers_the_shoulders_slowly() -> void:
	var drain: PowerData = load("res://data/powers/drain.tres")
	var poses: Array[RigPose] = _overlay_run(&"", func(_fighter: FighterState, opponent: FighterState) -> void:
		opponent.state = FighterState.State.CHANNELING
		opponent.power = drain)
	assert_gt(poses[1].pelvis.y, poses[0].pelvis.y)


func test_bolt_twists_the_shoulder_and_keeps_the_blade() -> void:
	var solver: PoseSolver = _solver(&"guardian")
	var fighter: FighterState = _fighter(&"guardian")
	fighter.state = FighterState.State.IDLE
	var guard: RigPose = RigPose.new()
	solver.solve(fighter, fighter, guard)
	solver.reactions.read(_reading(&"bolt"))
	fighter.state = FighterState.State.HIT
	fighter.stun_ticks = 12
	var pose: RigPose = RigPose.new()
	for tick in 3:
		solver.solve(fighter, fighter, pose)
		solver.advance(1.0 / 60.0)
	assert_gt(pose.turn, 0.0)
	assert_lt(absf(rad_to_deg(pose.torso_angle) - rad_to_deg(guard.torso_angle)), 12.0, "the bolt does not throw the body")
