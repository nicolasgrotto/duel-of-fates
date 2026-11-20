class_name ReactionPlayer
extends RefCounted

const DEFAULT_SET: ReactionSet = preload("res://data/reactions/sets/default.tres")
const BLADE: StringName = &"blade"
const SHOVE: StringName = &"shove"
const GUARD_BREAK: StringName = &"guard_break"
const HELD: StringName = &"held"
const CLASH: StringName = &"clash"
const FORCE: StringName = &"force"
const COLD: StringName = &"cold"
const SHOCK: StringName = &"shock"
const TUMBLE: StringName = &"tumble"
const FORCE_TOWARD: StringName = &"force_toward"
const BLUNT: StringName = &"blunt"
const BLUNT_LOW: StringName = &"blunt_low"
const HELD_SUSPENDED: StringName = &"held_suspended"
const MIND: StringName = &"mind"
const DRAIN: StringName = &"drain"
const BOLT: StringName = &"bolt"
const IMPACTS: ImpactTable = preload("res://data/impacts/impact_table.tres")

var reactions: ReactionSet = DEFAULT_SET
var identity: ReactionIdentity
var profiled: bool = false
var family: MotionFamily
var give: float = 1.0
var tremor_amplitude: float = 1.0
var tremor_rate: float = 1.0
var recovery: float = 1.0
var turn_gain: float = 1.0
var hit_heavy: bool = false
var hit_line: MoveData.Cut = MoveData.Cut.HORIZONTAL
var hit_behind: bool = false
var break_left: float = 0.0
var tumble_left: float = 0.0
var clash_left: float = 0.0
var rebounding: bool = false
var category: StringName = &""
var shock_time: float = 0.0
var release_left: float = 0.0
var tremor_scale: float = 1.0
var head_snap: float = 0.0
var body_shift: float = 0.0

var _jolt: ReactionClip
var _stagger: ReactionClip
var _stun: ReactionClip
var _choke: ReactionClip
var _rebound: ReactionClip
var _tumble: ReactionClip
var _tremor: ReactionClip
var _shock: ReactionClip
var _shocking: bool = false
var _force: ReactionClip
var _pull: ReactionClip
var _blunt: ReactionClip
var _blunt_low: ReactionClip
var _posing: ReactionClip
var _holding_tumble: bool = false
var clip_time: float = 0.0
var _extraction: ReactionClip
var _mind: ReactionClip
var _drain: ReactionClip
var _bolt: ReactionClip
var _mind_time: float = -1.0
var _drain_weight: float = 0.0
var _drained: bool = false
var overlay_crouch: float = 0.0
var overlay_lean: float = 0.0
var _freeze_time: float = 0.0


func setup(motion_family: MotionFamily, character_identity: ReactionIdentity = null) -> void:
	family = motion_family
	identity = character_identity
	profiled = family.reactions != null
	reactions = family.reactions if profiled else DEFAULT_SET
	give = identity.give if identity != null else 1.0
	tremor_amplitude = identity.tremor_amplitude if identity != null else 1.0
	tremor_rate = identity.tremor_rate if identity != null else 1.0
	recovery = identity.recovery if identity != null else 1.0
	turn_gain = identity.turn_gain if identity != null else 1.0
	_jolt = clip_for(BLADE)
	_stagger = clip_for(SHOVE)
	_stun = clip_for(GUARD_BREAK)
	_choke = clip_for(HELD)
	_rebound = clip_for(CLASH)
	_tumble = clip_for(TUMBLE)
	_force = clip_for(FORCE)
	_pull = clip_for(FORCE_TOWARD)
	_blunt = clip_for(BLUNT)
	_blunt_low = clip_for(BLUNT_LOW)
	_extraction = clip_for(HELD_SUSPENDED)
	_mind = clip_for(MIND)
	_drain = clip_for(DRAIN)
	_bolt = clip_for(BOLT)
	_tremor = clip_for(COLD)
	_shock = clip_for(SHOCK)


func clip_for(category: StringName) -> ReactionClip:
	if identity != null and identity.clips.has(category):
		return identity.clips[category]
	return reactions.clips.get(category, DEFAULT_SET.clips[category])


func origin(category: StringName) -> StringName:
	if identity != null and identity.clips.has(category):
		return &"character"
	return &"family" if reactions.clips.has(category) else &"default"


func read(reading: ImpactReading) -> void:
	var continuing: bool = reading.id() == SHOCK and category == SHOCK and (_shocking or release_left > 0.0)
	category = reading.id()
	if not continuing:
		shock_time = 0.0
	if category == SHOCK:
		release_left = 0.0
	_posing = _pose_clip(reading)
	if category == MIND:
		_mind_time = 0.0
	clip_time = 0.0


func _pose_clip(reading: ImpactReading) -> ReactionClip:
	match category:
		FORCE:
			return _pull if reading.toward else _force
		BLUNT:
			return _blunt_low if reading.low else _blunt
		BOLT:
			return _bolt
	return null


func take_hit(heavy: bool, move: MoveData, behind: bool) -> void:
	hit_heavy = heavy
	hit_line = PoseSolver.threat_line(move) if move != null else MoveData.Cut.HORIZONTAL
	hit_behind = behind


func guard_broken() -> void:
	break_left = reactions.break_time


func start_tumble() -> void:
	tumble_left = family.tumble_time


func start_clash() -> void:
	clash_left = _rebound.duration
	rebounding = true


func advance(delta: float) -> void:
	clash_left = maxf(clash_left - delta, 0.0)
	if not _holding_tumble:
		tumble_left = maxf(tumble_left - delta, 0.0)
	if _posing != null:
		clip_time += delta
	if _mind_time >= 0.0:
		_mind_time += delta
	var drain_step: float = delta / (_drain.entry if _drained else _drain.release)
	_drain_weight = clampf(_drain_weight + (drain_step if _drained else -drain_step), 0.0, 1.0)
	break_left = maxf(break_left - delta, 0.0)
	release_left = maxf(release_left - delta, 0.0)
	if _shocking:
		shock_time += delta


func begin(fighter: FighterState) -> void:
	if fighter.state != FighterState.State.HIT and clash_left == 0.0:
		rebounding = false
	if _shocking and not shocked(fighter):
		_shocking = false
		release_left = _shock.release
		category = &""
	if _posing != null and not posing(fighter):
		_posing = null
	_holding_tumble = false
	head_snap = 0.0
	body_shift = 0.0


func jolt(fighter: FighterState, pose: RigPose, guard_angle: float, guard_grip: Vector2) -> Vector2:
	var key: ReactionKey = _jolt.key
	var decay: float = exp(-Ticks.to_seconds(fighter.state_ticks) * _jolt.decay / (reactions.hold(hit_heavy) * recovery))
	var power: float = decay * reactions.jolt_scale(hit_heavy) * give
	var lean: float = key.lean * (_jolt.lean_floor + _jolt.lean_gain * power)
	var crouch: float = key.crouch * power
	if rebounding:
		pose.grip = guard_grip.lerp(_jolt.rebound.grip, decay)
		pose.blade_angle = lerpf(guard_angle, _jolt.rebound.blade, decay)
	else:
		pose.grip = guard_grip.lerp(key.grip, _jolt.grip_floor + _jolt.grip_gain * decay)
		pose.blade_angle = lerpf(guard_angle, key.blade, _jolt.blade_floor + _jolt.blade_gain * decay)
	pose.back_foot.x += key.back_foot.x * power
	pose.front_foot.y = key.front_foot.y * power
	head_snap = key.head * power
	body_shift = key.shift * power
	if not profiled:
		return Vector2(crouch, lean)
	match hit_line:
		MoveData.Cut.DESCENDING:
			crouch += reactions.descending_crouch * power
			head_snap += deg_to_rad(reactions.descending_head) * power
		MoveData.Cut.RISING:
			lean += reactions.rising_lean * power
			head_snap += deg_to_rad(reactions.rising_head) * power
		MoveData.Cut.THRUST:
			body_shift -= reactions.thrust_shift * power
			pose.back_foot.x -= reactions.thrust_shift * power
	if hit_behind:
		lean = -lean * reactions.behind_share
		head_snap = -head_snap
		body_shift = -body_shift * reactions.behind_share
	return Vector2(crouch, lean)


func shocked(fighter: FighterState) -> bool:
	return category == SHOCK and (fighter.state == FighterState.State.HIT or fighter.state == FighterState.State.STAGGERED)


func shock(pose: RigPose, guard_angle: float, guard_grip: Vector2) -> Vector2:
	_shocking = true
	var key: ReactionKey = _shock.key
	var swing: ReactionKey = _shock.swing
	var weight: float = (minf(shock_time / _shock.entry, 1.0) if _shock.entry > 0.0 else 1.0) * give
	var settle: float = minf(shock_time / _shock.duration, 1.0) * give
	var tremor: float = tremor_at(_shock, shock_time * tremor_rate) * tremor_scale * tremor_amplitude
	pose.grip = guard_grip.lerp(key.grip, weight) + Vector2(0.0, tremor)
	pose.off_hand = PoseSolver.RELAXED_HAND.lerp(key.off_hand, weight) + Vector2(0.0, -tremor)
	pose.open_hand = key.open_hand
	pose.blade_angle = lerpf(guard_angle, key.blade, weight) + tremor * swing.blade
	pose.front_foot.x += key.front_foot.x * weight
	pose.back_foot.x += key.back_foot.x * weight
	pose.tremble = key.tremble
	head_snap = key.head * weight
	body_shift = tremor * swing.shift
	return Vector2(key.crouch * settle, lerpf(family.lean, key.lean, weight))


func frame_category(fighter: FighterState) -> StringName:
	if shocked(fighter):
		return _shock.frame_category
	if posing(fighter):
		return _posing.frame_category
	match fighter.state:
		FighterState.State.HIT:
			return _declared(_jolt)
		FighterState.State.STAGGERED:
			return _declared(_stagger)
		FighterState.State.STUNNED:
			return _declared(_stun)
		FighterState.State.HELD:
			return _declared(_held_clip(fighter))
	return &""


func _held_clip(fighter: FighterState) -> ReactionClip:
	if fighter.held_by_choke:
		return _choke
	return _extraction if suspended(fighter) else _tremor


static func _declared(clip: ReactionClip) -> StringName:
	return clip.frame_category if clip.frame_category != &"hit" else &""


func posing(fighter: FighterState) -> bool:
	return _posing != null and (fighter.state == FighterState.State.HIT or fighter.state == FighterState.State.STAGGERED)


func posed(fighter: FighterState, pose: RigPose, guard_angle: float, guard_grip: Vector2) -> Vector2:
	var key: ReactionKey = _posing.key
	var weight: float = _envelope(fighter, _posing) * give
	_holding_tumble = _posing == _force
	if not _posing.holds_guard:
		pose.grip = guard_grip.lerp(key.grip, weight)
		pose.blade_angle = lerpf(guard_angle, key.blade, weight)
	pose.off_hand = PoseSolver.RELAXED_HAND.lerp(key.off_hand, weight)
	pose.open_hand = key.open_hand and weight > 0.5
	pose.front_foot += key.front_foot * weight
	pose.turn = key.turn * turn_gain * weight
	pose.back_foot += key.back_foot * weight
	head_snap = key.head * weight
	body_shift = key.shift * weight
	return Vector2(key.crouch * weight, lerpf(family.lean, key.lean, weight))


func _envelope(fighter: FighterState, clip: ReactionClip) -> float:
	var entry: float = minf(clip_time / clip.entry, 1.0) if clip.entry > 0.0 else 1.0
	var leaving: float = clampf(Ticks.to_seconds(fighter.stun_ticks) / (clip.release * recovery), 0.0, 1.0) if clip.release > 0.0 else 1.0
	return minf(entry, leaving)


func releasing() -> bool:
	return release_left > 0.0


func release(crouch: float) -> float:
	return crouch + _shock.key.crouch * give * release_left / _shock.release


func stagger(pose: RigPose, guard_angle: float, guard_grip: Vector2, time: float) -> float:
	var key: ReactionKey = _stagger.key
	var swing: ReactionKey = _stagger.swing
	var wobble: float = sin(time * _stagger.rate * reactions.stagger_rate) * reactions.stagger_wobble * give
	var lean: float = key.lean * give + wobble * swing.lean + reactions.stagger_lean
	pose.grip = guard_grip + Vector2(key.grip.x * give, key.grip.y * give + wobble * swing.grip.y)
	pose.blade_angle = guard_angle + key.blade * give + wobble * swing.blade
	pose.front_foot.x += key.front_foot.x * give
	pose.back_foot.x += key.back_foot.x * give
	pose.front_foot.y = -maxf(wobble, 0.0) * swing.front_foot.y
	head_snap = key.head * give
	pose.tremble = key.tremble
	return lean


func slump(pose: RigPose, time: float) -> float:
	var key: ReactionKey = _stun.key
	pose.grip = key.grip
	pose.blade_angle = key.blade + sin(time * _stun.rate) * _stun.swing.blade * reactions.stun_sway
	return key.lean + reactions.stun_lean + _break_accent()


func slump_crouch() -> float:
	return _stun.key.crouch + reactions.stun_crouch


func _break_accent() -> float:
	if break_left <= 0.0 or reactions.break_time <= 0.0:
		return 0.0
	return reactions.break_lean * break_left / reactions.break_time


func hold(pose: RigPose) -> float:
	var key: ReactionKey = _choke.key
	pose.grip = key.grip
	pose.off_hand = key.off_hand
	pose.open_hand = key.open_hand
	pose.blade_angle = key.blade
	pose.front_foot = key.front_foot
	pose.back_foot = key.back_foot
	return key.lean


func tumbling(fighter: FighterState) -> bool:
	return tumble_left > 0.0 and fighter.on_ground and not _holding_tumble


func tumble(solver: PoseSolver, pose: RigPose, crouch: float) -> float:
	var progress: float = 1.0 - tumble_left / family.tumble_time
	if family.acrobatic_recovery:
		solver.tuck(pose, sin(progress * PI))
		pose.spin = -TAU * ease(progress, _tumble.rate)
		return crouch - sin(progress * PI) * _tumble.lift
	var skid: float = 1.0 - smoothstep(0.5, 1.0, progress)
	var low: float = lerpf(crouch, solver.hip_height - family.skid_hip_height, skid)
	pose.off_hand = _tumble.key.off_hand + Vector2(0.0, solver.hip_height - low)
	pose.open_hand = true
	pose.back_foot.x += _tumble.key.back_foot.x * skid
	return low


func tumble_lean(lean: float) -> float:
	return lean if family.acrobatic_recovery else family.skid_lean * tumble_left / family.tumble_time


func skid_hand(fighter: FighterState, pose: RigPose) -> void:
	if not tumbling(fighter) or family.acrobatic_recovery:
		return
	var skid: float = 1.0 - smoothstep(0.5, 1.0, 1.0 - tumble_left / family.tumble_time)
	pose.off_hand = pose.off_hand.lerp(Vector2(_tumble.key.off_hand.x, 0.0), skid)


func recoiling() -> bool:
	return clash_left > 0.0


func recoil(pose: RigPose, lean: float, flow_hold: bool) -> float:
	var key: ReactionKey = _rebound.key
	var recoil: float = clash_left / _rebound.duration
	pose.grip += key.grip * recoil
	pose.blade_angle += key.blade * recoil
	if flow_hold:
		pose.off_hand = PoseSolver.RELAXED_HAND.lerp(key.off_hand, recoil)
		pose.open_hand = true
	return lean + key.lean * recoil


func recoil_shift(shift: float) -> float:
	var recoil: float = clash_left / _rebound.duration
	return shift + _rebound.key.shift * recoil


func frozen(fighter: FighterState) -> bool:
	return fighter.state == FighterState.State.HELD and not fighter.held_by_choke and category != HELD


func suspended(fighter: FighterState) -> bool:
	return fighter.state == FighterState.State.HELD and not fighter.held_by_choke and category == HELD


func suspend(pose: RigPose) -> Vector2:
	var key: ReactionKey = _extraction.key
	pose.grip = key.grip
	pose.off_hand = key.off_hand
	pose.open_hand = key.open_hand
	pose.blade_angle = key.blade
	pose.front_foot = key.front_foot
	pose.back_foot = key.back_foot
	head_snap = key.head
	return Vector2(key.crouch, key.lean)


func overlay(fighter: FighterState, opponent: FighterState, pose: RigPose) -> void:
	overlay_crouch = 0.0
	overlay_lean = 0.0
	_drained = opponent != null and opponent.state == FighterState.State.CHANNELING and opponent.power != null and _category_of(opponent.power) == DRAIN
	if fighter.twisted_ticks <= 0:
		_mind_time = -1.0
	if _mind_time >= 0.0:
		var sway: float = sin(_mind_time * TAU * _mind.rate) * give
		overlay_lean += sway * _mind.key.lean
		head_snap += sway * _mind.key.head
		if _mind_time < _mind.duration and fighter.is_free():
			pose.off_hand = _mind.key.off_hand
			pose.open_hand = _mind.key.open_hand
	if _drain_weight > 0.0:
		var drained: float = _drain_weight * give
		overlay_crouch += _drain.key.crouch * drained
		overlay_lean += _drain.key.lean * drained
		head_snap += _drain.key.head * drained


func overlaying() -> bool:
	return _mind_time >= 0.0 or _drain_weight > 0.0 or _drained


static func _category_of(power: PowerData) -> StringName:
	var kind: ImpactKind = IMPACTS.by_power.get(power.kind)
	return kind.id if kind != null else &""


func freeze_shake(fighter: FighterState, delta: float) -> float:
	var is_frozen: bool = frozen(fighter)
	_freeze_time = _freeze_time + delta if is_frozen else 0.0
	return tremor_at(_tremor, _freeze_time * tremor_rate) * tremor_scale * tremor_amplitude if is_frozen else 0.0


static func tremor_at(clip: ReactionClip, time: float) -> float:
	return clip.amplitude * clip.pattern[int(floorf(time * clip.rate)) % clip.pattern.size()]


func debug_line() -> String:
	return "reaction set %s  identity %s  clip %s %s  shock %.2f  release %.2f  hit %s %s behind %s  tumble %.2f  clash %.2f  break %.2f" % [reactions.resource_path.get_file().get_basename(), identity.resource_path.get_file().get_basename() if identity != null else "-", category if category != &"" else &"-", origin(category) if DEFAULT_SET.clips.has(category) else &"-", shock_time, release_left, "heavy" if hit_heavy else "light", MoveData.Cut.keys()[hit_line].to_lower(), hit_behind, tumble_left, clash_left, break_left]
