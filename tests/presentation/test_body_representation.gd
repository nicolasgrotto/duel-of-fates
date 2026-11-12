extends TestCase

const Sets = preload("res://tools/inspect/capture/sets.gd")
const TICK: float = 1.0 / 60.0
const STRIKE_GAP: float = 40.0
const LOCK_GAP: float = 30.0
const CHAIN_PRESS_TICKS: int = 8
const LOCK_PRESS_TICKS: int = 5
const SCENARIOS: Array[StringName] = [&"idle", &"walk", &"jump", &"light_chain", &"heavy", &"block", &"dodge", &"hit", &"blade_lock", &"cast", &"death"]
const SCENARIO_TICKS: Dictionary = {
	&"idle": 20, &"walk": 30, &"jump": 50, &"light_chain": 60, &"heavy": 60, &"block": 60, &"dodge": 40, &"hit": 40, &"blade_lock": 120, &"cast": 80, &"death": 200,
}
const REACHED: Array[int] = [
	FighterState.State.IDLE, FighterState.State.WALKING, FighterState.State.JUMPING, FighterState.State.ATTACKING, FighterState.State.HEAVY_ATTACK,
	FighterState.State.BLOCKING, FighterState.State.DODGING, FighterState.State.HIT, FighterState.State.BLADE_LOCK, FighterState.State.CASTING, FighterState.State.DEAD,
]


class Run:
	var fixture: DuelFixture
	var rig: FighterRig
	var solver: PoseSolver
	var pose: RigPose = RigPose.new()
	var shown: int = 0
	var ticks: int = 0
	var states: Dictionary = {}
	var outside_rule: PackedStringArray = []
	var mannequin_with_frame: PackedStringArray = []


func _start(id: StringName) -> Run:
	var data: CharacterData = CharacterRoster.character(id)
	var run: Run = Run.new()
	var cast: Array[CharacterData] = [data, DuelFixture.SHADOW]
	run.fixture = DuelFixture.create(null, null, 7, cast)
	run.fixture.skip_intro()
	run.rig = FighterRig.new()
	run.rig.build(data, data.costumes[0])
	run.solver = PoseSolver.new()
	run.solver.setup(data, data.art)
	return run


func _reset(run: Run, gap: float) -> void:
	var fixture: DuelFixture = run.fixture
	fixture.release(0)
	fixture.release(1)
	fixture.step_until(func() -> bool: return fixture.fighter(0).is_free() and fixture.fighter(1).is_free() and fixture.sim.lock_cooldown_ticks == 0, 240)
	for i in 2:
		fixture.fighter(i).health = fixture.fighter(i).max_health
		fixture.fighter(i).vigor = fixture.fighter(i).max_vigor
	fixture.place(gap)


func _drive(run: Run, scenario: StringName, tick: int) -> void:
	var fixture: DuelFixture = run.fixture
	var me: FighterState = fixture.fighter(0)
	match scenario:
		&"walk":
			fixture.intents[0].move_x = me.facing
		&"jump":
			if tick == 0:
				fixture.press(0, Intent.Command.JUMP)
		&"light_chain":
			if tick % CHAIN_PRESS_TICKS == 0:
				fixture.press(0, Intent.Command.LIGHT)
		&"heavy":
			if tick == 0:
				fixture.press(0, Intent.Command.HEAVY)
		&"block":
			fixture.hold(0, Intent.Command.BLOCK)
			if tick == 2:
				fixture.press(1, Intent.Command.HEAVY)
		&"dodge":
			if tick == 0:
				fixture.press(0, Intent.Command.DODGE)
		&"hit":
			if tick == 0:
				fixture.press(1, Intent.Command.LIGHT)
		&"blade_lock":
			if tick == 0:
				fixture.press(0, Intent.Command.HEAVY)
				fixture.press(1, Intent.Command.HEAVY)
			elif BladeLockResolver.is_active(fixture.sim) and tick % LOCK_PRESS_TICKS == 0:
				fixture.press(0, Intent.Command.LIGHT)
		&"cast":
			if tick == 0:
				me.flow = 100.0
				fixture.press(0, Intent.Command.POWER)
		&"death":
			if tick == 0:
				me.health = 1.0
				fixture.press(1, Intent.Command.HEAVY)


func _observe(run: Run, label: String) -> void:
	var fixture: DuelFixture = run.fixture
	var me: FighterState = fixture.fighter(0)
	run.solver.advance(TICK)
	run.solver.solve(me, fixture.fighter(1), run.pose)
	var category: StringName = BodyFrameSet.category_for(me)
	run.rig.body_category = category
	run.rig.apply(run.pose, me.facing, TICK)
	run.ticks += 1
	run.states[me.state] = true
	var drawn: DrawnBody = run.rig._drawn
	if drawn == null or not drawn.showing():
		return
	run.shown += 1
	var key: PackedFloat32Array = BodyFrameSet.key_from(run.rig._bones)
	if not drawn.frame_set.accepts(drawn.current, key, category):
		run.outside_rule.append("%s %s %s" % [label, FighterState.State.keys()[me.state], drawn.frame_set.frames[drawn.current].id])
	for part: CanvasItem in drawn._parts:
		if part.visible:
			run.mannequin_with_frame.append("%s %s" % [label, part.name])
			break


func _play(id: StringName) -> Run:
	var run: Run = _start(id)
	for scenario in SCENARIOS:
		_reset(run, LOCK_GAP if scenario == &"blade_lock" else STRIKE_GAP)
		for tick in SCENARIO_TICKS[scenario]:
			_drive(run, scenario, tick)
			run.fixture.step()
			run.fixture.intents[0].move_x = 0
			_observe(run, "%s %s %d" % [id, scenario, tick])
	return run


func test_every_shown_frame_obeys_the_selection_rule_and_hides_the_mannequin() -> void:
	var reached: Dictionary = {}
	for id in Sets.expand(PackedStringArray(["P18"])):
		var run: Run = _play(StringName(id))
		reached.merge(run.states)
		assert_eq(run.outside_rule, PackedStringArray(), "%s frames outside the selection rule" % id)
		assert_eq(run.mannequin_with_frame, PackedStringArray(), "%s mannequin pieces shown with the frame" % id)
		assert_gt(run.shown, run.ticks / 2, "%s still shows the drawn body most of the time (%d of %d)" % [id, run.shown, run.ticks])
		run.rig.free()
	for state in REACHED:
		assert_true(reached.has(state), "the scenarios reach %s" % FighterState.State.keys()[state])


func test_the_duel_builds_one_rig_per_fighter() -> void:
	var source: String = FileAccess.get_file_as_string("res://screens/duel/duel_screen.gd")
	assert_eq(source.count("FighterView.new()"), 1, "the duel screen creates fighters only through FighterView")
	for script_path in ["res://screens/duel/duel_screen.gd", "res://presentation/fighters/fighter_view.gd"]:
		var text: String = FileAccess.get_file_as_string(script_path)
		assert_false(text.contains("FighterPreview") or text.contains("StandingFighter"), "%s never adds a preview body to the duel" % script_path)
	assert_eq(FileAccess.get_file_as_string("res://presentation/fighters/fighter_view.gd").count("FighterRig.new()"), 1, "each FighterView owns one rig")
