extends TestCase

const TRAINING: TrainingConfig = preload("res://data/balance/training_config.tres")
const LESSONS: Array[LessonData] = [
	preload("res://data/lessons/tutorial.tres"),
	preload("res://data/lessons/guided_evade.tres"),
	preload("res://data/lessons/guided_exhaustion.tres"),
	preload("res://data/lessons/guided_lock.tres"),
]
const DUMMY_SEED: int = 7
const STEP_TICK_LIMIT: int = 1800
const WALK_TURN_TICKS: int = 45
const CHAIN_PRESS_TICKS: int = 4
const LOCK_PRESS_TICKS: int = 5
const PARRY_LEAD_TICKS: int = 2
const EVADE_LEAD_TICKS: int = 3
const STANCE_LEAD_TICKS: int = 8
const GAP_TOLERANCE: float = 10.0
const CLOSE_GAP: float = 34.0
const LOCK_GAP: float = 40.0
const STRIKE_GAP: float = 44.0
const DEFENSE_GAP: float = 60.0


func _traverse(lesson: LessonData) -> Dictionary:
	var rules: MatchRules = MatchRules.new()
	rules.endless = true
	rules.powers = false
	var fixture: DuelFixture = DuelFixture.create(rules)
	fixture.skip_intro()
	var tracker: LessonTracker = LessonTracker.new(lesson, DummyController.new(TRAINING, DUMMY_SEED), TRAINING)
	var visited: Array[int] = [tracker.step_index]
	var step_ticks: int = 0
	while not tracker.done and step_ticks < STEP_TICK_LIMIT:
		var index: int = tracker.step_index
		_drive(fixture, tracker)
		tracker.dummy.produce(fixture.sim, 1, fixture.intents[1])
		fixture.step()
		for e in fixture.sim.event_count:
			tracker.on_event(fixture.sim.events[e], fixture.sim)
		tracker.on_tick(fixture.sim)
		step_ticks += 1
		if tracker.step_index != index:
			step_ticks = 0
			if tracker.step() != null:
				visited.append(tracker.step_index)
	return {"done": tracker.done, "visited": visited, "stuck": tracker.step_index, "progress": tracker.progress}


func _drive(fixture: DuelFixture, tracker: LessonTracker) -> void:
	var intent: Intent = fixture.intents[0]
	intent.clear()
	if tracker.is_closing() or tracker.step() == null:
		return
	var sim: MatchSimulation = fixture.sim
	var me: FighterState = fixture.fighter(0)
	var other: FighterState = fixture.fighter(1)
	match tracker.step().goal:
		LessonStep.Goal.WALK:
			intent.move_x = 1 if (sim.tick / WALK_TURN_TICKS) % 2 == 0 else -1
		LessonStep.Goal.LIGHT_HIT:
			if _close_in(sim, intent, STRIKE_GAP) and me.is_free():
				intent.press(Intent.Command.LIGHT)
		LessonStep.Goal.CHAIN_HIT:
			if _close_in(sim, intent, STRIKE_GAP) and sim.tick % CHAIN_PRESS_TICKS == 0:
				intent.press(Intent.Command.LIGHT)
		LessonStep.Goal.HEAVY_HIT, LessonStep.Goal.WOUND, LessonStep.Goal.EXHAUST:
			if _close_in(sim, intent, STRIKE_GAP) and me.is_free():
				intent.press(Intent.Command.HEAVY)
		LessonStep.Goal.GUARD_BREAK:
			if _close_in(sim, intent, STRIKE_GAP) and me.is_free() and me.vigor >= me.vigor_cost_of(me.character.heavy) * 2.0:
				intent.press(Intent.Command.HEAVY)
		LessonStep.Goal.BLOCK:
			if _close_in(sim, intent, STRIKE_GAP):
				intent.hold(Intent.Command.BLOCK)
		LessonStep.Goal.PARRY_HEAVY, LessonStep.Goal.COUNTER:
			if _close_in(sim, intent, DEFENSE_GAP) and _startup_left(other, true) == PARRY_LEAD_TICKS:
				intent.press(Intent.Command.BLOCK)
			if other.state == FighterState.State.STAGGERED and other.stagger_counterable and me.is_free() and me.freeze_ticks == 0:
				intent.press(Intent.Command.LIGHT)
		LessonStep.Goal.SHOVE:
			if _close_in(sim, intent, CLOSE_GAP, false):
				intent.hold(Intent.Command.BLOCK)
				if me.state == FighterState.State.BLOCKING:
					intent.press(Intent.Command.LIGHT)
		LessonStep.Goal.LOCK_WIN:
			_start_or_win_lock(sim, intent, Intent.Command.HEAVY)
		LessonStep.Goal.PRESS_WIN:
			_start_or_win_lock(sim, intent, Intent.Command.LIGHT)
		LessonStep.Goal.DISENGAGE:
			if BladeLockResolver.can_disengage(sim):
				intent.press(Intent.Command.HEAVY)
			elif not BladeLockResolver.is_active(sim) and _close_in(sim, intent, LOCK_GAP) and _both_free(sim) and sim.lock_cooldown_ticks == 0:
				intent.press(Intent.Command.HEAVY)
		LessonStep.Goal.ABILITY:
			if me.is_free():
				intent.press(Intent.Command.SPECIAL)
		LessonStep.Goal.ABILITY_ANSWER:
			if _close_in(sim, intent, DEFENSE_GAP) and _startup_left(other, true) == STANCE_LEAD_TICKS:
				intent.press(Intent.Command.SPECIAL)
		LessonStep.Goal.EVADE, LessonStep.Goal.EVADE_STREAK, LessonStep.Goal.EVADE_PUNISH:
			if _close_in(sim, intent, STRIKE_GAP) and _startup_left(other, false) == EVADE_LEAD_TICKS:
				intent.press(Intent.Command.EVADE)
			elif me.evade_succeeded and me.is_free():
				intent.press(Intent.Command.LIGHT)
		LessonStep.Goal.SPIN_DODGE:
			if _close_in(sim, intent, CLOSE_GAP, false) and me.is_free():
				intent.move_x = me.facing
				intent.press(Intent.Command.DODGE)


func _start_or_win_lock(sim: MatchSimulation, intent: Intent, opener: Intent.Command) -> void:
	if BladeLockResolver.is_active(sim):
		if sim.tick % LOCK_PRESS_TICKS == 0:
			intent.press(Intent.Command.LIGHT)
	elif _close_in(sim, intent, LOCK_GAP) and _both_free(sim) and sim.lock_cooldown_ticks == 0:
		intent.press(opener)


func _both_free(sim: MatchSimulation) -> bool:
	return sim.fighters[0].is_free() and sim.fighters[1].is_free()


func _close_in(sim: MatchSimulation, intent: Intent, target: float, back_off: bool = true) -> bool:
	var me: FighterState = sim.fighters[0]
	var gap: float = absf(sim.fighters[1].x - me.x) - sim.config.body_width
	if gap > target + GAP_TOLERANCE:
		intent.move_x = me.facing
		return false
	if back_off and gap < target - GAP_TOLERANCE:
		intent.move_x = -me.facing
		return false
	return true


func _startup_left(attacker: FighterState, heavy_only: bool) -> int:
	if not attacker.is_attacking() or attacker.move == null or attacker.move_phase != FighterState.Phase.STARTUP:
		return -1
	if heavy_only and not attacker.move.is_heavy():
		return -1
	return attacker.move_startup_ticks() - attacker.phase_ticks


func test_every_lesson_is_traversed_step_by_step() -> void:
	for lesson in LESSONS:
		var result: Dictionary = _traverse(lesson)
		var expected: Array[int] = []
		for index in lesson.steps.size():
			expected.append(index)
		var stuck: String = lesson.steps[result["stuck"]].text_key if result["stuck"] < lesson.steps.size() else "closing"
		assert_eq(result["visited"], expected, "%s visits every step in order" % lesson.id)
		assert_true(result["done"], "%s ends; stuck at %s with progress %d" % [lesson.id, stuck, result["progress"]])


func test_lesson_traversal_replays_identically() -> void:
	for lesson in LESSONS:
		assert_eq(_traverse(lesson), _traverse(lesson), "%s traversal is deterministic" % lesson.id)
