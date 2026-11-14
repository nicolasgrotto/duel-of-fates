class_name PoseSolver
extends RefCounted

const FLOW_PALM_GAP: float = 26.0
const FLOW_HOLD_LEAN_BACK: float = 14.0
const FLOW_HELD_SHORT: float = 16.0
const FLOW_HOLD_GRIP: Vector2 = Vector2(-4.0, -12.0)
const FLOW_HOLD_ANGLE: float = 125.0
const FLOW_CLASH_HAND: Vector2 = Vector2(40.0, -50.0)
enum GuardHand { MAIN, OFF, BOTH }

const POWER_VFX: PowerVfxConfig = preload("res://data/balance/power_vfx_config.tres")

const COMBAT: CombatConfig = preload("res://data/balance/combat_config.tres")
const HIP_HEIGHT_FALLBACK: float = 72.0
const HIGH_WINDUP_LIMIT: float = -100.0
const LOW_WINDUP_LIMIT: float = 45.0
const LOCK_GRIP: Vector2 = Vector2(22.0, -44.0)
const LOCK_ANGLE: float = -62.0
const HIT_GRIP: Vector2 = Vector2(6.0, -20.0)
const HIT_ANGLE: float = 52.0
const STUN_GRIP: Vector2 = Vector2(12.0, -8.0)
const STUN_ANGLE: float = 96.0
const WINDUP_GRIP: Vector2 = Vector2(-6.0, -40.0)
const HEAVY_WINDUP_GRIP: Vector2 = Vector2(-8.0, -54.0)
const STRIKE_GRIP: Vector2 = Vector2(24.0, -28.0)
const STANCE_GRIP: Vector2 = Vector2(20.0, -30.0)
const STANCE_ANGLE: float = -35.0
const CAST_GRIP: Vector2 = Vector2(-8.0, -28.0)
const CAST_ANGLE: float = 150.0
const CAST_HAND: Vector2 = Vector2(32.0, -42.0)
const SHOT_HAND: Vector2 = Vector2(38.0, -48.0)
const SHOT_KICK: float = 6.0
const SHOT_GRIP: Vector2 = Vector2(32.0, -34.0)
const SHOT_BLADE_ANGLE: float = -95.0
const SHOT_LOWERED_GRIP: Vector2 = Vector2(4.0, -6.0)
const SHOT_LOWERED_ANGLE: float = 35.0
const INVOKE_HAND: Vector2 = Vector2(10.0, -88.0)
const INVOKE_ANGLE: float = 100.0
const GROUND_HAND: Vector2 = Vector2(26.0, 6.0)
const SELF_HAND: Vector2 = Vector2(14.0, -38.0)
const REPULSE_DRAW_HAND: Vector2 = Vector2(-2.0, -40.0)
const REPULSE_PALM_HAND: Vector2 = Vector2(42.0, -40.0)
const REPULSE_HOLD: float = 0.45
const PULL_CLAW_HAND: Vector2 = Vector2(-8.0, -42.0)
const PULL_HOLD: float = 0.5
const CLEAVE_HIGH_GRIP: Vector2 = Vector2(-12.0, -64.0)
const CLEAVE_HIGH_ANGLE: float = -140.0
const CLEAVE_FLOOR_GRIP: Vector2 = Vector2(30.0, 10.0)
const CLEAVE_FLOOR_ANGLE: float = 76.0
const CLEAVE_WINDUP_SHARE: float = 0.55
const CLEAVE_HOLD: float = 0.3
const REPULSE_RECOIL: float = 8.0
const CHOKED_GRIP: Vector2 = Vector2(8.0, -50.0)
const CHOKED_HAND: Vector2 = Vector2(4.0, -54.0)
const TREMOR: float = 1.2
const RELAXED_HAND: Vector2 = Vector2(-4.0, -30.0)
const SHOVE_HAND: Vector2 = Vector2(34.0, -38.0)
const TUCK_FRONT: Vector2 = Vector2(14.0, -20.0)
const TUCK_BACK: Vector2 = Vector2(-10.0, -26.0)
const EXHAUSTED_DROP: float = 16.0
const OFF_HAND_SPACING: float = 5.5
const LANDING_CROUCH: float = 12.0
const LANDING_TIME: float = 0.12
const HEAVY_SCALE: float = 1.6
const ANTICIPATION_EASE: float = 2.4
const SWING_SMOOTHING: float = 0.35
const FOLLOW_SHARE: float = 0.35
const SHOULDER_LEAD: float = 2.0
const CUT_WINDUP: Dictionary = {
	MoveData.Cut.DESCENDING: Vector2(-4.0, -50.0),
	MoveData.Cut.RISING: Vector2(-8.0, -4.0),
	MoveData.Cut.HORIZONTAL: Vector2(14.0, -36.0),
	MoveData.Cut.THRUST: Vector2(0.0, -34.0),
	MoveData.Cut.SPIN: Vector2(18.0, -36.0),
	MoveData.Cut.SCISSOR: Vector2(10.0, -58.0),
}
const CUT_STRIKE: Dictionary = {
	MoveData.Cut.DESCENDING: Vector2(24.0, -18.0),
	MoveData.Cut.RISING: Vector2(22.0, -46.0),
	MoveData.Cut.HORIZONTAL: Vector2(28.0, -34.0),
	MoveData.Cut.THRUST: Vector2(42.0, -32.0),
	MoveData.Cut.SPIN: Vector2(26.0, -34.0),
	MoveData.Cut.SCISSOR: Vector2(30.0, -42.0),
}
const HEAVY_CUT_LIFT: float = 8.0
const HORIZONTAL_TWIST: float = 2.5
const THRUST_SHIFT: float = 8.0
const OFF_SWAY: float = 6.0
const OFF_SWING: float = 40.0
const ARC_CENTER: Vector2 = Vector2(-2.0, -34.0)
const MAX_FROM_REACH: float = 60.0
const HIT_DECAY: float = 9.0
const KNEEL_DROP: float = 30.0
const WOUNDED_ARM_DROP: float = 18.0
const LIMP_DIP: float = 5.0
const LIMP_STRIDE: float = 0.45
const DASH_LOW_TUCK_GRIP: Vector2 = Vector2(-14.0, -6.0)
const DASH_LOW_TUCK_ANGLE: float = 160.0
const DASH_HIGH_TUCK_GRIP: Vector2 = Vector2(-6.0, -46.0)
const DASH_HIGH_TUCK_ANGLE: float = -150.0
const DASH_RISING_GRIP: Vector2 = Vector2(26.0, -50.0)
const DASH_RISING_ANGLE: float = -60.0
const DASH_FALLING_GRIP: Vector2 = Vector2(28.0, -14.0)
const DASH_FALLING_ANGLE: float = 40.0
const DASH_HOLD: float = 0.35
const DASH_TWIRL_TURNS: float = 2.0
const THROW_WINDUP_GRIP: Vector2 = Vector2(-14.0, -44.0)
const THROW_RELEASE_GRIP: Vector2 = Vector2(40.0, -42.0)
const THROW_CATCH_HAND: Vector2 = Vector2(30.0, -44.0)
const DUAL_THROW_OFFSET: Vector2 = Vector2(-4.0, 12.0)
const CATCH_REACH: float = 0.6
const THRUST_CHAMBER_GRIP: Vector2 = Vector2(2.0, -36.0)
const THRUST_EXTEND_GRIP: Vector2 = Vector2(46.0, -34.0)
const THRUST_ANGLE: float = 0.0
const RISING_LOW_GRIP: Vector2 = Vector2(-12.0, -2.0)
const RISING_HIGH_GRIP: Vector2 = Vector2(14.0, -74.0)
const FLURRY_REACH: float = 36.0
const FLURRY_RISE: float = 14.0
const LUNGE_CHAMBER_GRIP: Vector2 = Vector2(-4.0, -6.0)
const LUNGE_EXTEND_GRIP: Vector2 = Vector2(52.0, -24.0)
const PLUNGE_RAISED_GRIP: Vector2 = Vector2(4.0, -56.0)
const PLUNGE_RAISED_ANGLE: float = -100.0
const PLUNGE_THRUST_GRIP: Vector2 = Vector2(16.0, -10.0)
const PLUNGE_THRUST_ANGLE: float = 70.0
const PLUNGE_CUT_GRIP: Vector2 = Vector2(26.0, 2.0)
const PLUNGE_CUT_ANGLE: float = 78.0
const PLUNGE_TILT: float = 0.45
const PLUNGE_CUT_SPEED: float = 5.0
const PLUNGE_THRUST_SPEED: float = 8.0
const PLUNGE_HOLD: float = 0.3
const PLUNGE_KNEEL: float = 26.0
const REBOUND_GRIP: Vector2 = Vector2(4.0, -50.0)
const REBOUND_ANGLE: float = -125.0
const HIT_LEAN: float = -26.0
const CLASH_RECOIL_TIME: float = 0.22
const EVADE_HOLD_TIME: float = 0.32
const EVADE_RELEASE_TIME: float = 0.2
const EVADE_ENTRY_TICKS: float = 3.0
const EVADE_GRIP_PULL: Vector2 = Vector2(-10.0, -6.0)
const EVADE_BLADE_LIFT: float = -28.0
const EVADE_TRAIL_WEIGHT: float = 0.3
const CLASH_LEAN: float = 12.0
const CLASH_SHIFT: float = 6.0
const CLASH_BLADE: float = 22.0
const LOCK_FACE_HEIGHT: float = 66.0
const LOCK_SLIDE: float = 7.0
const LOCK_PUSH: float = 5.0
const LOCK_PULSE_DECAY: float = 10.0
const PRESS_FACE_HEIGHT: float = 48.0
const PRESS_TILT: float = 8.0
const PRESS_STEP: float = 8.0
const JUMP_APEX_SPEED: float = 260.0
const FLIP_EASE: float = 0.6
const FLIP_GRIP: Vector2 = Vector2(20.0, -30.0)
const FLIP_BLADE_ANGLE: float = -10.0
const TUMBLE_LIFT: float = 26.0
const FINISH_HOLD_GRIP: Vector2 = Vector2(30.0, -34.0)
const FINISH_HOLD_ANGLE: float = 4.0
const FINISH_HOLD_BLEND: float = 0.2
const SPIN_DODGE_GRIP: Vector2 = Vector2(-2.0, -18.0)
const SPIN_DODGE_ANGLE: float = 110.0
const EVADE_POSES: Array[Vector3] = [Vector3(12.0, -24.0, -8.0), Vector3(30.0, 6.0, -4.0), Vector3(4.0, -36.0, -14.0), Vector3(22.0, -12.0, 6.0)]
const SKID_CROUCH: float = 22.0
const SKID_LEAN: float = -20.0
const SKID_HAND: Vector2 = Vector2(-22.0, -2.0)
const GUARD_BLEND_FLOOR: float = 0.01

var character: CharacterData
var family: MotionFamily
var hip_height: float = HIP_HEIGHT_FALLBACK
var time: float = 0.0
var walk_phase: float = 0.0
var flip_progress: float = -1.0
var vault_progress: float = -1.0
var tumble_left: float = 0.0
var finish_hold_left: float = 0.0
var kneeling: bool = false
var motion: FinisherMotion
var motion_time: float = -1.0
var intro: IntroData
var intro_time: float = -1.0
var _stage_from: PoseKey
var _stage_to: PoseKey
var _stage_weight: float = 0.0
var _stage_keep: float = 1.0
var landing_left: float = 0.0

var _attack_key: int = -1
var _guard_angle: float = 0.0
var _guard_grip: Vector2 = Vector2.ZERO
var _from_angle: float = 0.0
var _from_grip: Vector2 = Vector2.ZERO
var _body_shift: float = 0.0
var _head_snap: float = 0.0
var _lock_presses: int = 0
var _lock_pulse: float = 0.0
var clash_left: float = 0.0
var rebounding: bool = false
var block_line: MoveData.Cut = MoveData.Cut.HORIZONTAL
var afterimage: bool = false
var evade_hold_left: float = 0.0
var evade_hold_streak: int = 0
var instinct_hold_left: float = 0.0
var instinct_hold_motion: FighterState.InstinctMotion = FighterState.InstinctMotion.LEAN
var guard: GuardTracker = GuardTracker.new()
var bolt_contact: float = -1.0
var rival_lock_style: CharacterData.LockStyle = CharacterData.LockStyle.BLADE
var _guard_prediction: RigPose = RigPose.new()
var _guard_weapon: WeaponPose = WeaponPose.new()
var _guard_heavy: bool = false
var guard_hand: GuardHand = GuardHand.MAIN
var _guard_threat_id: int = 0
var _guard_blows: int = 0
var _guard_off_weight: float = 0.0
var _guard_cross_weight: float = 0.0


func setup(data: CharacterData, art: FighterArt) -> void:
	character = data
	family = data.family
	guard.configure(family)
	guard.reverse = family.block_reverse and cos(deg_to_rad(data.guard_angle)) < 0.0
	if art != null:
		hip_height = art.dim("thigh") + art.dim("shin") + art.dim("ankle")


func advance(delta: float) -> void:
	time += delta
	guard.advance(delta)
	landing_left = maxf(landing_left - delta, 0.0)
	clash_left = maxf(clash_left - delta, 0.0)
	evade_hold_left = maxf(evade_hold_left - delta, 0.0)
	instinct_hold_left = maxf(instinct_hold_left - delta, 0.0)
	tumble_left = maxf(tumble_left - delta, 0.0)
	finish_hold_left = maxf(finish_hold_left - delta, 0.0)
	if motion_time >= 0.0:
		motion_time += delta
		if motion_time > motion.end_time():
			stop_motion()
	if vault_progress >= 0.0:
		vault_progress = minf(vault_progress + delta / family.vault_time, 1.0)
	_lock_pulse = maxf(_lock_pulse - delta * LOCK_PULSE_DECAY, 0.0)


func solve(fighter: FighterState, opponent: FighterState, pose: RigPose) -> void:
	if fighter.state == FighterState.State.BLOCKING:
		guard.begin(ArmGeometry.to_body(pose.grip, pose), pose.blade_angle)
	else:
		guard.active = false
		_reset_guard_hand()
	var guard_angle: float = character.guard_angle
	var guard_grip: Vector2 = character.guard_grip
	if fighter.exhausted:
		guard_angle += EXHAUSTED_DROP
		guard_grip.y += EXHAUSTED_DROP * 0.5
	if fighter.wound == FighterState.Wound.ARM:
		guard_angle += WOUNDED_ARM_DROP
		guard_grip += Vector2(-3.0, WOUNDED_ARM_DROP * 0.45)
	_track_attack(fighter, pose, guard_angle, guard_grip)
	_guard_angle = guard_angle
	_guard_grip = guard_grip
	if fighter.state != FighterState.State.HIT and clash_left == 0.0:
		rebounding = false
	_body_shift = 0.0
	_head_snap = 0.0
	afterimage = false
	var breath: float = sin(time * 2.2) * family.breath * (2.0 if fighter.exhausted else 1.0)
	var crouch: float = family.crouch + breath + LANDING_CROUCH * clampf(landing_left / LANDING_TIME, 0.0, 1.0)
	var lean: float = family.lean + (6.0 if fighter.exhausted else 0.0)
	pose.spin = 0.0
	pose.turn = 0.0
	pose.open_hand = false
	pose.tremble = false
	pose.trail = false
	pose.off_trail = false
	pose.hand_spacing = 0.0
	pose.arm_extension = 0.0
	pose.sidearm_raise = 0.0
	pose.sidearm_draw = 0.0
	pose.sidearm_active = false
	pose.sidearm_angle = 0.0
	pose.front_elbow_hint = family.front_elbow
	pose.back_elbow_hint = family.back_elbow
	pose.grip = guard_grip
	pose.blade_angle = guard_angle + sin(time * 1.3) * family.sway
	pose.front_foot = Vector2(family.stance_width * 0.5, 0.0)
	pose.back_foot = Vector2(-family.stance_width * 0.5, 0.0)
	pose.off_hand = RELAXED_HAND
	var off_free: bool = false
	match fighter.state:
		FighterState.State.WALKING:
			_walk(fighter, pose)
			crouch += absf(sin(walk_phase)) * family.bob
			if fighter.wound == FighterState.Wound.LEG:
				crouch += maxf(sin(walk_phase), 0.0) * LIMP_DIP
		FighterState.State.JUMPING:
			_jump_pose(fighter, pose)
		FighterState.State.ATTACKING, FighterState.State.HEAVY_ATTACK:
			var extra: Vector2 = _attack(fighter, pose, guard_angle, guard_grip)
			crouch += extra.x
			lean += extra.y
			_raise_sidearm(fighter, pose)
			off_free = fighter.move != null and fighter.move.kind == MoveData.Kind.SHOVE
		FighterState.State.BLOCKING:
			crouch += family.block_crouch * guard.engagement
			lean += (family.block_lean + guard.lean) * guard.engagement
			pose.front_foot.x *= lerpf(1.0, family.block_stance, guard.engagement)
			pose.back_foot.x *= lerpf(1.0, family.block_stance, guard.engagement)
			if fighter.vx != 0.0:
				_walk(fighter, pose)
			_block(fighter, opponent, pose, crouch, lean)
		FighterState.State.DODGING:
			var dodge: Vector2 = _dodge(fighter, pose)
			crouch += dodge.x
			lean += dodge.y
		FighterState.State.BLADE_LOCK:
			var lock: Vector2 = _blade_lock(fighter, opponent, pose)
			crouch += lock.x
			lean = lock.y
		FighterState.State.HIT:
			var jolt: float = exp(-Ticks.to_seconds(fighter.state_ticks) * HIT_DECAY)
			lean = HIT_LEAN * (0.4 + 0.6 * jolt)
			crouch += 6.0 * jolt
			if rebounding:
				pose.grip = guard_grip.lerp(REBOUND_GRIP, jolt)
				pose.blade_angle = lerpf(guard_angle, REBOUND_ANGLE, jolt)
			else:
				pose.grip = guard_grip.lerp(HIT_GRIP, 0.4 + 0.6 * jolt)
				pose.blade_angle = lerpf(guard_angle, HIT_ANGLE, 0.5 + 0.5 * jolt)
			pose.back_foot.x -= 8.0 * jolt
			pose.front_foot.y = -4.0 * jolt
			_head_snap = -0.5 * jolt
			_body_shift = -6.0 * jolt
			off_free = true
		FighterState.State.STAGGERED:
			var wobble: float = sin(time * 7.0)
			lean = -14.0 + wobble * 5.0
			pose.grip = guard_grip + Vector2(-14.0, 12.0 + wobble * 3.0)
			pose.blade_angle = guard_angle + 40.0 + wobble * 8.0
			pose.front_foot.x += 4.0
			pose.back_foot.x -= 6.0
			pose.front_foot.y = -maxf(wobble, 0.0) * 3.0
			_head_snap = -0.25
			pose.tremble = true
			off_free = true
		FighterState.State.STUNNED:
			lean = 30.0
			crouch += 12.0
			pose.grip = STUN_GRIP
			pose.blade_angle = STUN_ANGLE + sin(time * 1.6) * 5.0
			off_free = true
		FighterState.State.DEAD:
			pose.grip = HIT_GRIP
			pose.blade_angle = HIT_ANGLE
			off_free = true
			match MoveData.Limb.HEAD if kneeling else fighter.finisher_limb:
				MoveData.Limb.HEAD:
					crouch += KNEEL_DROP
					lean = 16.0
					pose.front_foot = Vector2(14.0, 0.0)
					pose.back_foot = Vector2(-20.0, 0.0)
					pose.grip = STUN_GRIP
					pose.blade_angle = STUN_ANGLE
				MoveData.Limb.LEG:
					crouch += KNEEL_DROP * 0.6
					lean = -12.0
		FighterState.State.CASTING, FighterState.State.CHANNELING:
			var cast: Vector2 = _cast(fighter, pose)
			crouch += cast.x
			lean += cast.y
		FighterState.State.HELD:
			if fighter.held_by_choke:
				pose.grip = CHOKED_GRIP
				pose.off_hand = CHOKED_HAND
				pose.open_hand = true
				pose.blade_angle = STUN_ANGLE
				pose.front_foot = Vector2(6.0, 8.0)
				pose.back_foot = Vector2(-4.0, 12.0)
				lean = -10.0
	if fighter.singularity_throw_ticks > 0 and fighter.is_alive():
		pose.off_hand = PULL_CLAW_HAND
		pose.open_hand = false
		lean -= POWER_VFX.instinct_lean * 0.5
	if fighter.singularity_ticks > 0 and fighter.singularity_phase == FighterState.SingularityPhase.FORMATION and fighter.is_free():
		pose.off_hand = CAST_HAND
		pose.open_hand = true
	var held_weight: float = evade_hold_weight(fighter)
	if held_weight > 0.0:
		var held: Vector2 = _evade_pose(evade_hold_streak, held_weight, pose)
		crouch += held.x
		lean += held.y
		afterimage = held_weight > EVADE_TRAIL_WEIGHT
	if instinct_hold_left > 0.0 and fighter.is_alive() and not fighter.is_attacking():
		var evade: Vector2 = _instinct_evade(pose)
		crouch += evade.x
		lean += evade.y
	var staged_track: PoseTrack = null
	if intro != null and intro_time >= 0.0 and not intro.keys.is_empty():
		staged_track = intro
		var staged: Vector2 = _stage(intro, intro_time, pose, crouch, lean)
		crouch = staged.x
		lean = staged.y
	if finish_hold_left > 0.0 and fighter.is_alive():
		var hold: float = minf(finish_hold_left / FINISH_HOLD_BLEND, 1.0)
		pose.grip = pose.grip.lerp(FINISH_HOLD_GRIP, hold)
		pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(pose.blade_angle), deg_to_rad(FINISH_HOLD_ANGLE), hold))
		pose.front_foot.x += 14.0 * hold
		pose.back_foot.x -= 14.0 * hold
		crouch += 12.0 * hold
		lean = lerpf(lean, 10.0, hold)
	if motion_time >= 0.0 and fighter.is_alive():
		staged_track = motion
		var acted: Vector2 = _stage(motion, motion_time, pose, crouch, lean)
		crouch = acted.x
		lean = acted.y
	if fighter.blade_out and (fighter.is_free() or fighter.state == FighterState.State.BLOCKING):
		pose.grip = pose.grip.lerp(THROW_CATCH_HAND, CATCH_REACH)
		pose.open_hand = true
		if _holds_two_blades():
			pose.off_hand = THROW_CATCH_HAND + DUAL_THROW_OFFSET
	if fighter.is_airborne() and fighter.state != FighterState.State.JUMPING:
		_tuck(pose, 0.7)
	if tumble_left > 0.0 and fighter.on_ground:
		crouch = _tumble(pose, crouch)
		lean = family.skid_lean * tumble_left / family.tumble_time if not family.acrobatic_recovery else lean
	pose.pelvis = Vector2(_body_shift, -hip_height + crouch)
	if clash_left > 0.0:
		var recoil: float = clash_left / CLASH_RECOIL_TIME
		lean -= CLASH_LEAN * recoil
		_body_shift -= CLASH_SHIFT * recoil
		pose.grip += Vector2(-CLASH_SHIFT, -4.0) * recoil
		pose.blade_angle -= CLASH_BLADE * recoil
		pose.pelvis.x = _body_shift
		if character.lock_style == CharacterData.LockStyle.FLOW_HOLD:
			pose.off_hand = RELAXED_HAND.lerp(FLOW_CLASH_HAND, recoil)
			pose.open_hand = true
	pose.torso_angle = deg_to_rad(lean)
	pose.head_angle = -pose.torso_angle * 0.55 + _head_snap
	pose.grip += pose.pelvis
	if off_free and pose.off_hand == RELAXED_HAND:
		pose.off_hand = RELAXED_HAND + pose.pelvis
	elif pose.off_hand == RELAXED_HAND:
		_place_off_hand(fighter, pose)
	else:
		pose.off_hand += pose.pelvis
	if _holds_two_blades():
		_place_second_blade(fighter, pose, off_free)
	if staged_track != null and _stage_keep < 1.0:
		_stage_off_hand(pose)
	pose.grip = pose.pelvis + (pose.grip - pose.pelvis).rotated(pose.torso_angle)
	pose.off_hand = pose.pelvis + (pose.off_hand - pose.pelvis).rotated(pose.torso_angle)
	if tumble_left > 0.0 and fighter.on_ground and not family.acrobatic_recovery:
		var skid: float = 1.0 - smoothstep(0.5, 1.0, 1.0 - tumble_left / family.tumble_time)
		pose.off_hand = pose.off_hand.lerp(Vector2(SKID_HAND.x, 0.0), skid)
	_set_arm_intent(fighter, pose)
	var adjust: Vector2 = FighterAnatomy.of(character.anatomy).grip_offset().rotated(pose.torso_angle)
	pose.grip += adjust
	pose.off_hand += adjust
	ArmGeometry.constrain(pose, character)


func start_motion(finisher: FinisherMotion) -> void:
	motion = finisher
	motion_time = 0.0 if finisher != null and not finisher.keys.is_empty() else -1.0


func stop_motion() -> void:
	motion = null
	motion_time = -1.0


func _set_arm_intent(fighter: FighterState, pose: RigPose) -> void:
	if fighter.is_attacking() and fighter.move != null:
		var move: MoveData = fighter.move
		var progress: float = _progress(fighter, move)
		if fighter.move_phase == FighterState.Phase.STARTUP:
			pose.front_elbow_hint = family.front_elbow.lerp(family.windup_elbow, progress)
		if fighter.move_phase == FighterState.Phase.ACTIVE:
			pose.front_elbow_hint = family.windup_elbow.lerp(family.front_elbow, progress)
			if move.cut == MoveData.Cut.THRUST or move.technique_style in [MoveData.TechniqueStyle.THRUST, MoveData.TechniqueStyle.LUNGE, MoveData.TechniqueStyle.FLURRY]:
				pose.arm_extension = progress
	if fighter.power != null and fighter.power.kind == PowerData.Kind.REPULSE and fighter.power_phase != FighterState.Phase.STARTUP:
		pose.arm_extension = 1.0


func _stage(track: PoseTrack, at: float, pose: RigPose, crouch: float, lean: float) -> Vector2:
	var settle: float = smoothstep(track.last_time(), track.end_time(), at)
	var first: PoseKey = track.keys[0]
	var enter: float = smoothstep(0.0, first.time, at) if track.lead_in and first.time > 0.0 else 1.0
	var keep: float = maxf(settle, 1.0 - enter)
	_stage_keep = keep
	if keep >= 1.0:
		return Vector2(crouch, lean)
	var index: int = 0
	while index < track.keys.size() - 1 and track.keys[index].time < at:
		index += 1
	var to: PoseKey = track.keys[index]
	var from: PoseKey = track.keys[maxi(index - 1, 0)]
	var weight: float = 1.0 if to == from or at >= to.time else smoothstep(from.time, to.time, at)
	_stage_from = from
	_stage_to = to
	_stage_weight = weight
	var angle: float = lerpf(from.blade_angle, to.blade_angle + 360.0 * to.twirl, weight)
	pose.grip = from.grip.lerp(to.grip, weight).lerp(pose.grip, keep)
	pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(angle), deg_to_rad(pose.blade_angle), keep))
	pose.open_hand = to.open_hand and keep < 0.5
	pose.trail = pose.trail or (to.trail and weight < 1.0 and keep < 0.5)
	pose.off_trail = pose.off_trail or (to.off_trail and weight < 1.0 and keep < 0.5)
	pose.front_foot.x += lerpf(from.step, to.step, weight) * (1.0 - keep)
	pose.sidearm_raise = lerpf(from.sidearm, to.sidearm, weight) * (1.0 - keep)
	if character.weapon.sidearm == WeaponData.Sidearm.HILT_EMITTER and pose.sidearm_raise > 0.0:
		pose.grip = pose.grip.lerp(SHOT_GRIP, pose.sidearm_raise)
		pose.blade_angle = lerpf(pose.blade_angle, SHOT_BLADE_ANGLE, pose.sidearm_raise)
	if to.turn != 0.0 and weight < 1.0:
		pose.turn = TAU * to.turn * weight
	_head_snap = deg_to_rad(lerpf(from.head, to.head, weight)) * (1.0 - keep)
	return Vector2(lerpf(lerpf(from.crouch, to.crouch, weight), crouch, keep), lerpf(lerpf(from.lean, to.lean, weight), lean, keep))


func _stage_off_hand(pose: RigPose) -> void:
	var from: PoseKey = _stage_from
	var to: PoseKey = _stage_to
	if character.weapon.sidearm == WeaponData.Sidearm.HILT_EMITTER and (from.sidearm > 0.0 or to.sidearm > 0.0 or from.places_off_hand or to.places_off_hand):
		return
	var kept_hand: Vector2 = pose.off_hand - pose.pelvis
	var start: Vector2 = from.off_hand if from.places_off_hand else kept_hand
	var end: Vector2 = to.off_hand if to.places_off_hand else kept_hand
	pose.off_hand = pose.pelvis + start.lerp(end, _stage_weight).lerp(kept_hand, _stage_keep)
	var placed: bool = from.places_off_hand or to.places_off_hand
	if placed:
		var free: float = lerpf(float(from.places_off_hand), float(to.places_off_hand), _stage_weight) * (1.0 - _stage_keep)
		if free > 0.0:
			pose.hand_spacing = 0.0
	if _holds_two_blades() or placed:
		var angle: float = lerpf(from.off_blade_angle, to.off_blade_angle + 360.0 * to.off_twirl, _stage_weight)
		pose.off_blade_angle = rad_to_deg(lerp_angle(deg_to_rad(angle), deg_to_rad(pose.off_blade_angle), _stage_keep))


func _block(fighter: FighterState, opponent: FighterState, pose: RigPose, crouch: float, lean: float) -> void:
	if opponent.is_attacking() and opponent.move != null and opponent.move.is_blade():
		block_line = threat_line(opponent.move)
	var rest: Vector2 = _guard_grip + family.block_grip_offset
	var rest_angle: float = _guard_angle + family.block_angle_offset + sin(time * 1.3) * family.sway
	var threatened: bool = opponent.is_attacking() and opponent.move != null and opponent.move.can_clash() and opponent.move_phase != FighterState.Phase.RECOVERY
	var contact: float = 0.0
	if bolt_contact >= 0.0:
		threatened = true
		_guard_heavy = false
		guard_hand = GuardHand.MAIN
		contact = bolt_contact
		guard.predicted_base = guard.live_base
		guard.predicted_tip = guard.live_tip
	elif threatened:
		_guard_heavy = opponent.move.is_heavy()
		_choose_guard_hand(opponent.move)
		contact = Ticks.to_seconds(maxi(opponent.move.startup_ticks() - opponent.phase_ticks, 0)) if opponent.move_phase == FighterState.Phase.STARTUP else 0.0
		_forecast_guard(fighter, opponent)
	elif fighter.stun_ticks <= 0:
		_guard_heavy = false
		guard_hand = GuardHand.MAIN
		_guard_threat_id = 0
	var pelvis: Vector2 = Vector2(0.0, -hip_height + crouch)
	guard.follow(rest, rest_angle, pelvis, deg_to_rad(lean), character.art.dim("scale"), character.weapon, threatened, fighter.stun_ticks > 0, contact)
	_guard_prediction.pelvis = pelvis
	_guard_prediction.torso_angle = deg_to_rad(lean)
	_guard_prediction.grip = pelvis + guard.target_position.rotated(_guard_prediction.torso_angle)
	_guard_prediction.blade_angle = rad_to_deg(guard.target_angle)
	_guard_prediction.hand_spacing = 0.0
	_guard_prediction.off_hand = RELAXED_HAND
	_place_off_hand(fighter, _guard_prediction)
	ArmGeometry.constrain(_guard_prediction, character)
	var haft: bool = character.weapon.kind == WeaponData.Kind.STAFF or character.weapon.kind == WeaponData.Kind.LANCE
	guard.fit_grip(ArmGeometry.to_body(_guard_prediction.grip, _guard_prediction), _guard_prediction.torso_angle, threatened and guard.has_live and not haft)
	guard.integrate()
	if not guard.has_live and opponent.is_attacking() and opponent.move != null:
		var fallback: Vector2 = rest
		var fallback_angle: float = family.block_line_angles.w
		match block_line:
			MoveData.Cut.DESCENDING:
				fallback = family.block_high_grip
				fallback_angle = family.block_line_angles.x
			MoveData.Cut.RISING:
				fallback = family.block_low_grip
				fallback_angle = family.block_line_angles.y
			MoveData.Cut.THRUST:
				fallback = family.block_thrust_grip
				fallback_angle = family.block_line_angles.z
		guard.fallback(fallback, fallback_angle)
	pose.grip = guard.position
	pose.blade_angle = rad_to_deg(guard.angle)


func _forecast_guard(fighter: FighterState, opponent: FighterState) -> void:
	var data: CharacterData = opponent.character
	var other_family: MotionFamily = data.family
	var move: MoveData = opponent.move
	var power: float = HEAVY_SCALE if move.is_heavy() else 1.0
	var grip: Vector2 = CUT_STRIKE.get(move.cut, STRIKE_GRIP) * Vector2(other_family.strike_reach, 1.0)
	var angle: float = move.blade_angle_strike
	match move.technique_style:
		MoveData.TechniqueStyle.THRUST, MoveData.TechniqueStyle.FLURRY:
			grip = THRUST_EXTEND_GRIP
		MoveData.TechniqueStyle.LUNGE:
			grip = LUNGE_EXTEND_GRIP
		MoveData.TechniqueStyle.RISING:
			grip = RISING_HIGH_GRIP
		MoveData.TechniqueStyle.PLUNGE:
			grip = PLUNGE_CUT_GRIP if other_family.plunge_cut == MoveData.Cut.DESCENDING else PLUNGE_THRUST_GRIP
			angle = PLUNGE_CUT_ANGLE if other_family.plunge_cut == MoveData.Cut.DESCENDING else PLUNGE_THRUST_ANGLE
		MoveData.TechniqueStyle.DASH:
			grip = DASH_FALLING_GRIP if other_family.dash_cut == MoveData.Cut.DESCENDING else DASH_RISING_GRIP
	var hip: float = data.art.dim("thigh") + data.art.dim("shin") + data.art.dim("ankle")
	_guard_prediction.pelvis = Vector2(other_family.lunge * power, -hip + other_family.crouch + other_family.heavy_crouch * power)
	_guard_prediction.torso_angle = deg_to_rad(other_family.lean + other_family.strike_lean * power)
	_guard_prediction.grip = _guard_prediction.pelvis + grip.rotated(_guard_prediction.torso_angle)
	_guard_prediction.blade_angle = angle
	_guard_prediction.hand_spacing = 0.0
	_guard_prediction.off_hand = _guard_prediction.pelvis + other_family.free_hand.rotated(_guard_prediction.torso_angle)
	ArmGeometry.constrain(_guard_prediction, data)
	_guard_weapon.compute(data.weapon, _guard_prediction)
	var mirror: Vector2 = Vector2(opponent.facing * fighter.facing, 1.0) * data.art.dim("scale")
	var origin: Vector2 = Vector2((opponent.x - fighter.x) * fighter.facing, fighter.y - opponent.y)
	guard.predicted_base = origin + _guard_weapon.blade_base * mirror
	guard.predicted_tip = origin + _guard_weapon.tip() * mirror


func guard_recoiled(heavy: bool, parry: bool) -> void:
	guard.recoil(heavy, parry)
	_guard_blows += 1


func guard_debug_lines() -> PackedStringArray:
	return PackedStringArray([
		"guard intercept %.1f, %.1f  contact %.3f s" % [guard.intercept.x, guard.intercept.y, guard.contact_time],
		"guard velocity %.1f, %.1f  angle velocity %.1f" % [guard.velocity.x, guard.velocity.y, rad_to_deg(guard.angular_velocity)],
		"guard hand %s" % GuardHand.keys()[guard_hand],
	])


static func threat_line(move: MoveData) -> MoveData.Cut:
	if move.cut != MoveData.Cut.ARC:
		return MoveData.Cut.HORIZONTAL if move.cut == MoveData.Cut.SPIN or move.cut == MoveData.Cut.SCISSOR else move.cut
	if move.technique_style == MoveData.TechniqueStyle.THRUST or move.technique_style == MoveData.TechniqueStyle.LUNGE or move.technique_style == MoveData.TechniqueStyle.FLURRY:
		return MoveData.Cut.THRUST
	if move.blade_angle_windup <= HIGH_WINDUP_LIMIT:
		return MoveData.Cut.DESCENDING
	if move.blade_angle_windup >= LOW_WINDUP_LIMIT:
		return MoveData.Cut.RISING
	return MoveData.Cut.HORIZONTAL


func _walk(fighter: FighterState, pose: RigPose) -> void:
	var backward: bool = signf(fighter.vx) != float(fighter.facing) and fighter.vx != 0.0
	var phase: float = walk_phase * (-1.0 if backward else 1.0)
	var front_stride: float = family.stride * (LIMP_STRIDE if fighter.wound == FighterState.Wound.LEG else 1.0)
	pose.front_foot.x += sin(phase) * front_stride
	pose.front_foot.y = -maxf(cos(phase), 0.0) * 5.0
	pose.back_foot.x -= sin(phase) * family.stride
	pose.back_foot.y = -maxf(-cos(phase), 0.0) * 5.0


func _blade_lock(fighter: FighterState, opponent: FighterState, pose: RigPose) -> Vector2:
	if fighter.lock_presses > _lock_presses:
		_lock_pulse = 1.0
	_lock_presses = fighter.lock_presses
	var press: bool = fighter.lock_press
	var lock: BladeLockConfig = COMBAT.blade_lock
	var steps: float = float(lock.press_presses_to_win if press else lock.presses_to_win)
	var pressure: float = clampf(float(fighter.lock_presses - opponent.lock_presses) / steps, -1.0, 1.0)
	var push: float = _lock_pulse
	var half: float = maxf(absf(opponent.x - fighter.x) * 0.5, 20.0)
	pose.grip = LOCK_GRIP + Vector2(pressure * LOCK_SLIDE * 0.5 + push * LOCK_PUSH, -pressure * 3.0)
	var cross: Vector2 = Vector2(half + pressure * LOCK_SLIDE, -LOCK_FACE_HEIGHT)
	if press:
		var tilt: float = PRESS_TILT if (fighter.lock_presses + opponent.lock_presses) % 2 == 0 else -PRESS_TILT
		pose.grip.y += LOCK_FACE_HEIGHT - PRESS_FACE_HEIGHT
		cross = Vector2(half + pressure * PRESS_STEP, -PRESS_FACE_HEIGHT + tilt)
		pose.front_foot.x += pressure * PRESS_STEP
		pose.back_foot.x += pressure * PRESS_STEP
	pose.blade_angle = rad_to_deg((cross - pose.grip).angle())
	if character.lock_style == CharacterData.LockStyle.FLOW_HOLD:
		pose.off_hand = cross - Vector2(FLOW_PALM_GAP, 0.0) + Vector2(push * LOCK_PUSH, 0.0)
		pose.open_hand = true
		pose.grip = FLOW_HOLD_GRIP
		pose.blade_angle = FLOW_HOLD_ANGLE
	elif rival_lock_style == CharacterData.LockStyle.FLOW_HOLD:
		cross.x -= FLOW_HELD_SHORT
		pose.blade_angle = rad_to_deg((cross - pose.grip).angle())
	pose.front_foot.x = family.stance_width * 0.35
	pose.back_foot.x = -family.stance_width * 0.75 - maxf(pressure, 0.0) * 6.0
	pose.tremble = true
	_body_shift = pressure * (PRESS_STEP if press else 4.0) + push * 2.0
	if character.lock_style == CharacterData.LockStyle.FLOW_HOLD:
		_body_shift -= FLOW_HOLD_LEAN_BACK
	var lean: float = family.lock_lean * (1.0 + pressure * 0.5) + push * 4.0
	return Vector2(family.lock_crouch - pressure * 4.0 + (6.0 if press else 0.0), lean * (0.7 if press else 1.0))


func start_evade_hold(streak: int) -> void:
	evade_hold_left = EVADE_HOLD_TIME
	evade_hold_streak = maxi(streak - 1, 0)


func start_instinct_hold(motion: FighterState.InstinctMotion) -> void:
	instinct_hold_left = POWER_VFX.instinct_hold_time
	instinct_hold_motion = motion


func evade_hold_weight(fighter: FighterState) -> float:
	if evade_hold_left <= 0.0 or not fighter.is_alive():
		return 0.0
	if fighter.state != FighterState.State.IDLE and fighter.state != FighterState.State.WALKING:
		return 0.0
	return smoothstep(0.0, EVADE_RELEASE_TIME, evade_hold_left)


func holds_evade(fighter: FighterState) -> bool:
	return evade_hold_weight(fighter) > EVADE_TRAIL_WEIGHT


func _evade_pose(streak: int, weight: float, pose: RigPose) -> Vector2:
	var shape: Vector3 = evade_pose_for(streak)
	pose.back_foot.x += shape.z * weight
	pose.grip += EVADE_GRIP_PULL * weight
	pose.blade_angle += EVADE_BLADE_LIFT * weight
	_body_shift += shape.z * 0.5 * weight
	return Vector2(shape.x, shape.y) * weight


func start_tumble() -> void:
	tumble_left = family.tumble_time


func is_vaulting() -> bool:
	return vault_progress >= 0.0 and vault_progress < 1.0


func vault_turned() -> bool:
	return vault_progress >= 0.5


func _tumble(pose: RigPose, crouch: float) -> float:
	var progress: float = 1.0 - tumble_left / family.tumble_time
	if family.acrobatic_recovery:
		_tuck(pose, sin(progress * PI))
		pose.spin = -TAU * ease(progress, -1.6)
		return crouch - sin(progress * PI) * TUMBLE_LIFT
	var skid: float = 1.0 - smoothstep(0.5, 1.0, progress)
	var low: float = lerpf(crouch, hip_height - family.skid_hip_height, skid)
	pose.off_hand = SKID_HAND + Vector2(0.0, hip_height - low)
	pose.open_hand = true
	pose.back_foot.x -= 10.0 * skid
	return low


func _jump_pose(fighter: FighterState, pose: RigPose) -> void:
	var rise: float = clampf(fighter.vy / JUMP_APEX_SPEED, -1.0, 1.0)
	if rise > 0.0:
		_tuck(pose, 1.0 - rise * 0.55)
		pose.back_foot += Vector2(-6.0, 4.0) * rise
	else:
		_tuck(pose, 1.0 + rise * 0.45)
		pose.front_foot += Vector2(4.0, 6.0) * -rise
	if is_vaulting():
		var roll: float = ease(vault_progress, FLIP_EASE)
		_tuck(pose, 1.0)
		pose.grip = FLIP_GRIP
		pose.blade_angle = FLIP_BLADE_ANGLE
		pose.spin = TAU * roll if not vault_turned() else -TAU * (1.0 - roll)
		return
	if flip_progress >= 0.0 and flip_progress < 1.0 and family.flip_on_double_jump:
		var turn: float = ease(flip_progress, FLIP_EASE)
		_tuck(pose, 1.0)
		pose.grip = FLIP_GRIP
		pose.blade_angle = FLIP_BLADE_ANGLE
		pose.spin = TAU * family.double_jump_turns * turn
		if family.double_jump_corkscrew:
			pose.turn = TAU * turn
		if family.air_twirl:
			pose.blade_angle += 720.0 * turn


func _tuck(pose: RigPose, amount: float) -> void:
	pose.front_foot = pose.front_foot.lerp(TUCK_FRONT, amount)
	pose.back_foot = pose.back_foot.lerp(TUCK_BACK, amount)


func _attack(fighter: FighterState, pose: RigPose, guard_angle: float, guard_grip: Vector2) -> Vector2:
	var move: MoveData = fighter.move
	if move == null:
		return Vector2.ZERO
	if move.kind == MoveData.Kind.STANCE:
		var ready: float = 1.0 if fighter.move_phase == FighterState.Phase.ACTIVE else 1.0 - _progress(fighter, move)
		pose.grip = guard_grip.lerp(STANCE_GRIP, ready)
		pose.blade_angle = lerpf(guard_angle, STANCE_ANGLE, ready)
		return Vector2(8.0 * ready, -4.0 * ready)
	if move.kind == MoveData.Kind.SHOVE:
		var push: float = _progress(fighter, move)
		var amount: float = ease(push, 0.5) if fighter.move_phase != FighterState.Phase.RECOVERY else 1.0 - push
		if fighter.move_phase == FighterState.Phase.ACTIVE:
			amount = 1.0
		pose.off_hand = RELAXED_HAND.lerp(SHOVE_HAND, amount)
		pose.open_hand = amount > 0.3
		pose.grip = guard_grip + Vector2(-8.0, 4.0) * amount
		pose.front_foot.x += family.heavy_step * amount
		_body_shift = family.lunge * amount
		return Vector2(4.0 * amount, 16.0 * amount)
	if move.technique_style == MoveData.TechniqueStyle.WAVE:
		return _projected_cut(fighter, pose)
	if move.technique_style == MoveData.TechniqueStyle.SHOT:
		return _shot(fighter, pose)
	if move.technique_style == MoveData.TechniqueStyle.DASH:
		return _dash_slash(fighter, pose, move, guard_angle, guard_grip)
	if move.technique_style == MoveData.TechniqueStyle.PLUNGE:
		return _plunge(fighter, pose, move, guard_angle, guard_grip)
	if move.technique_style != MoveData.TechniqueStyle.ARC:
		return _technique(fighter, pose, move, guard_angle, guard_grip)
	var heavy: bool = move.is_heavy()
	var power: float = HEAVY_SCALE if heavy else 1.0
	var windup_grip: Vector2 = (HEAVY_WINDUP_GRIP if heavy else WINDUP_GRIP) * Vector2(family.windup_pull, 1.0)
	var strike_grip: Vector2 = STRIKE_GRIP * Vector2(family.strike_reach, 1.0)
	if move.cut != MoveData.Cut.ARC:
		windup_grip = CUT_WINDUP[move.cut] * Vector2(family.windup_pull, 1.0)
		strike_grip = CUT_STRIKE[move.cut] * Vector2(family.strike_reach, 1.0)
		if heavy and move.cut == MoveData.Cut.DESCENDING:
			windup_grip.y -= HEAVY_CUT_LIFT
	var progress: float = _visual_progress(fighter, move)
	var crouch: float = 0.0
	var lean: float = 0.0
	var step: float = family.heavy_step if heavy else family.heavy_step * 0.5
	match _visual_phase(fighter, move):
		FighterState.Phase.STARTUP:
			var eased: float = 1.0 - pow(1.0 - progress, ANTICIPATION_EASE)
			pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(_from_angle), deg_to_rad(move.blade_angle_windup), eased))
			pose.grip = _arc(_from_grip, windup_grip, eased)
			lean = family.windup_lean * power * eased
			crouch = family.heavy_crouch * 0.4 * power * eased
			_body_shift = -family.windup_shift * power * eased
			pose.back_foot.x -= 2.0 * power * eased
			pose.turn = _cut_turn(move.cut, eased, false)
		FighterState.Phase.ACTIVE:
			var swing: float = lerpf(progress, smoothstep(0.0, 1.0, progress), SWING_SMOOTHING)
			var body: float = 1.0 - pow(1.0 - swing, SHOULDER_LEAD)
			var wrist: float = pow(swing, family.wrist_lag)
			pose.blade_angle = lerpf(move.blade_angle_windup, move.blade_angle_strike, wrist)
			pose.grip = _arc(windup_grip, strike_grip, swing)
			lean = lerpf(family.windup_lean * power, family.strike_lean * power, body)
			crouch = lerpf(family.heavy_crouch * 0.4, family.heavy_crouch, body) * power
			_body_shift = lerpf(-family.windup_shift, family.lunge, body) * power
			pose.front_foot.x += step * body
			pose.back_foot.x -= 2.0 * power * (1.0 - body)
			pose.trail = fighter.move_phase == FighterState.Phase.ACTIVE
			pose.turn = _cut_turn(move.cut, swing, true)
			if move.cut == MoveData.Cut.THRUST:
				_body_shift += THRUST_SHIFT * body
				pose.front_foot.x += THRUST_SHIFT * body
		FighterState.Phase.RECOVERY:
			var share: float = family.recover_share
			var through: float = 1.0 - pow(1.0 - minf(progress / share, 1.0), 2.0)
			var settle: float = smoothstep(share * 0.6, 1.0, progress)
			var sweep: float = signf(move.blade_angle_strike - move.blade_angle_windup)
			var follow: float = move.blade_angle_strike + sweep * family.follow_through * through
			var follow_grip: Vector2 = strike_grip + Vector2(family.follow_through * 0.12, family.follow_through * 0.2 * sweep) * through
			pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(follow), deg_to_rad(guard_angle), settle))
			pose.grip = _arc(follow_grip, guard_grip, settle)
			lean = family.strike_lean * power * (1.0 - settle)
			crouch = family.heavy_crouch * power * (1.0 - settle)
			_body_shift = family.lunge * power * (1.0 - settle)
			pose.front_foot.x += step * (1.0 - settle)
			if family.finisher_twirl and _is_last_chain(fighter):
				pose.blade_angle += 360.0 * smoothstep(0.1, 0.9, progress)
			if family.one_hand_follow and heavy and settle < 1.0:
				pose.off_hand = family.free_hand + Vector2(-family.follow_through * 0.3, -family.follow_through * 0.2) * (1.0 - settle)
	if move.is_aerial():
		_tuck(pose, 0.8)
		_body_shift = 0.0
	return Vector2(crouch, lean)


func _dash_slash(fighter: FighterState, pose: RigPose, move: MoveData, guard_angle: float, guard_grip: Vector2) -> Vector2:
	var progress: float = _visual_progress(fighter, move)
	var descending: bool = family.dash_cut == MoveData.Cut.DESCENDING
	var tuck_grip: Vector2 = DASH_HIGH_TUCK_GRIP if descending else DASH_LOW_TUCK_GRIP
	var tuck_angle: float = DASH_HIGH_TUCK_ANGLE if descending else DASH_LOW_TUCK_ANGLE
	var strike_grip: Vector2 = DASH_FALLING_GRIP if descending else DASH_RISING_GRIP
	var strike_angle: float = DASH_FALLING_ANGLE if descending else DASH_RISING_ANGLE
	match _visual_phase(fighter, move):
		FighterState.Phase.STARTUP:
			var ramp: float = 1.0 - pow(1.0 - minf(progress * 2.0, 1.0), 2.0)
			pose.grip = _from_grip.lerp(tuck_grip, ramp)
			pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(_from_angle), deg_to_rad(tuck_angle), ramp))
			if family.dash_twirl:
				pose.blade_angle += 360.0 * DASH_TWIRL_TURNS * progress
			pose.front_foot.x += 18.0 * ramp
			pose.back_foot.x -= 18.0 * ramp
			pose.back_foot.y = -6.0 * ramp
			_body_shift = 12.0 * ramp
			afterimage = progress > 0.2
			return Vector2(20.0 * ramp, 34.0 * ramp)
		FighterState.Phase.ACTIVE:
			var swing: float = 1.0 - pow(1.0 - progress, 2.0)
			pose.grip = _arc(tuck_grip, strike_grip, swing)
			pose.blade_angle = lerpf(tuck_angle, strike_angle, swing)
			pose.trail = fighter.move_phase == FighterState.Phase.ACTIVE
			pose.front_foot.x += 18.0
			pose.back_foot.x -= 14.0
			_body_shift = lerpf(12.0, 8.0, swing)
			return Vector2(lerpf(20.0, 10.0, swing), lerpf(34.0, 6.0 if descending else -6.0, swing))
	var settle: float = smoothstep(DASH_HOLD, 1.0, progress)
	pose.grip = strike_grip.lerp(guard_grip, settle)
	pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(strike_angle), deg_to_rad(guard_angle), settle))
	pose.front_foot.x += 18.0 * (1.0 - settle)
	pose.back_foot.x -= 14.0 * (1.0 - settle)
	_body_shift = 8.0 * (1.0 - settle)
	return Vector2(10.0 * (1.0 - settle), (6.0 if descending else -6.0) * (1.0 - settle))


func _plunge(fighter: FighterState, pose: RigPose, move: MoveData, guard_angle: float, guard_grip: Vector2) -> Vector2:
	var progress: float = _visual_progress(fighter, move)
	var cutting: bool = family.plunge_cut == MoveData.Cut.DESCENDING
	var strike_grip: Vector2 = PLUNGE_CUT_GRIP if cutting else PLUNGE_THRUST_GRIP
	var strike_angle: float = PLUNGE_CUT_ANGLE if cutting else PLUNGE_THRUST_ANGLE
	match _visual_phase(fighter, move):
		FighterState.Phase.STARTUP:
			var ramp: float = 1.0 - pow(1.0 - progress, ANTICIPATION_EASE)
			_tuck(pose, 1.0)
			pose.grip = _from_grip.lerp(PLUNGE_RAISED_GRIP, ramp)
			pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(_from_angle), deg_to_rad(PLUNGE_RAISED_ANGLE), ramp))
			pose.spin = -PLUNGE_TILT * 0.5 * ramp
			if family.plunge_pirouette:
				pose.turn = TAU * ramp
			return Vector2(0.0, -10.0 * ramp)
		FighterState.Phase.ACTIVE:
			var swing: float = minf(progress * (PLUNGE_CUT_SPEED if cutting else PLUNGE_THRUST_SPEED), 1.0)
			_tuck(pose, 0.8)
			pose.grip = _arc(PLUNGE_RAISED_GRIP, strike_grip, swing)
			pose.blade_angle = lerpf(PLUNGE_RAISED_ANGLE, strike_angle, swing)
			pose.spin = PLUNGE_TILT * swing
			pose.trail = fighter.move_phase == FighterState.Phase.ACTIVE
			return Vector2(0.0, 18.0 * swing)
	var settle: float = smoothstep(PLUNGE_HOLD, 1.0, progress)
	pose.grip = strike_grip.lerp(guard_grip, settle)
	pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(strike_angle), deg_to_rad(guard_angle), settle))
	pose.front_foot.x += 10.0 * (1.0 - settle)
	pose.back_foot = pose.back_foot.lerp(Vector2(-16.0, -2.0), 1.0 - settle)
	return Vector2(PLUNGE_KNEEL * (1.0 - settle), 24.0 * (1.0 - settle))


static func _cut_turn(cut: MoveData.Cut, amount: float, active: bool) -> float:
	match cut:
		MoveData.Cut.HORIZONTAL:
			return HORIZONTAL_TWIST * (1.0 - amount) if active else HORIZONTAL_TWIST * amount
		MoveData.Cut.SPIN:
			return PI + PI * amount if active else PI * amount
	return 0.0


func _technique(fighter: FighterState, pose: RigPose, move: MoveData, guard_angle: float, guard_grip: Vector2) -> Vector2:
	var progress: float = _visual_progress(fighter, move)
	var ramp: float = 1.0
	var swing: float = 1.0
	match _visual_phase(fighter, move):
		FighterState.Phase.STARTUP:
			ramp = 1.0 - pow(1.0 - progress, ANTICIPATION_EASE)
			swing = 0.0
		FighterState.Phase.ACTIVE:
			swing = progress
		FighterState.Phase.RECOVERY:
			ramp = 1.0 - smoothstep(FOLLOW_SHARE * 0.6, 1.0, progress)
	var active: bool = fighter.move_phase == FighterState.Phase.ACTIVE
	var start_grip: Vector2 = _from_grip
	var start_angle: float = _from_angle
	var crouch: float = 0.0
	var lean: float = 0.0
	var windup_grip: Vector2 = guard_grip
	var strike_grip: Vector2 = guard_grip
	var angle: float = guard_angle
	match move.technique_style:
		MoveData.TechniqueStyle.THROW:
			windup_grip = THROW_WINDUP_GRIP
			strike_grip = THROW_RELEASE_GRIP
			angle = lerpf(move.blade_angle_windup, move.blade_angle_strike, swing)
			pose.off_hand = RELAXED_HAND.lerp(THROW_CATCH_HAND, ramp * swing)
			if _holds_two_blades():
				pose.off_hand = THROW_WINDUP_GRIP.lerp(THROW_RELEASE_GRIP, swing).lerp(RELAXED_HAND, 1.0 - ramp) + DUAL_THROW_OFFSET
			pose.open_hand = swing > 0.0
			lean = lerpf(-8.0, 16.0, swing) * ramp
			pose.front_foot.x += 10.0 * swing * ramp
		MoveData.TechniqueStyle.THRUST:
			windup_grip = THRUST_CHAMBER_GRIP
			strike_grip = THRUST_EXTEND_GRIP
			angle = lerpf(THRUST_ANGLE - 6.0, THRUST_ANGLE, swing)
			crouch = 6.0 * ramp
			lean = lerpf(-4.0, 18.0, swing) * ramp
			pose.front_foot.x += 18.0 * swing * ramp
			pose.back_foot.x -= 6.0 * ramp
			_body_shift = 12.0 * swing * ramp
		MoveData.TechniqueStyle.RISING:
			windup_grip = RISING_LOW_GRIP
			strike_grip = RISING_HIGH_GRIP
			angle = lerpf(move.blade_angle_windup, move.blade_angle_strike, swing)
			crouch = lerpf(18.0, -6.0, swing) * ramp
			lean = lerpf(12.0, -8.0, swing) * ramp
		MoveData.TechniqueStyle.FLURRY:
			var stab: int = mini(int(swing * float(maxi(move.multi_hits, 1))), maxi(move.multi_hits, 1) - 1)
			var reach: float = sin(fposmod(swing * maxi(move.multi_hits, 1), 1.0) * PI) if active else 0.0
			windup_grip = THRUST_CHAMBER_GRIP
			strike_grip = THRUST_CHAMBER_GRIP + Vector2(FLURRY_REACH * reach, -FLURRY_RISE * float(stab % 2))
			angle = THRUST_ANGLE + (-14.0 if stab % 2 == 1 else 6.0)
			lean = 14.0 * ramp
			pose.front_foot.x += 8.0 * ramp
			swing = 1.0 if active else swing
		MoveData.TechniqueStyle.LUNGE:
			windup_grip = LUNGE_CHAMBER_GRIP
			strike_grip = LUNGE_EXTEND_GRIP
			angle = lerpf(move.blade_angle_windup, move.blade_angle_strike, swing)
			crouch = lerpf(10.0, 6.0, swing) * ramp
			lean = lerpf(-6.0, 22.0, swing) * ramp
			pose.front_foot.x += 24.0 * swing * ramp
			pose.back_foot.x -= 10.0 * ramp
			_body_shift = lerpf(-6.0, 18.0, swing) * ramp
	match _visual_phase(fighter, move):
		FighterState.Phase.STARTUP:
			pose.grip = _arc(start_grip, windup_grip, ramp)
			pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(start_angle), deg_to_rad(angle), ramp))
		FighterState.Phase.ACTIVE:
			pose.grip = _arc(windup_grip, strike_grip, swing)
			pose.blade_angle = angle
			pose.trail = fighter.move_phase == FighterState.Phase.ACTIVE
		FighterState.Phase.RECOVERY:
			pose.grip = _arc(guard_grip, strike_grip, ramp)
			pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(guard_angle), deg_to_rad(angle), ramp))
	return Vector2(crouch, lean)


func _arc(from: Vector2, to: Vector2, weight: float) -> Vector2:
	var chord: Vector2 = to - from
	var middle: Vector2 = (from + to) * 0.5
	var outward: Vector2 = (middle - ARC_CENTER)
	if outward.length_squared() < 0.01:
		outward = Vector2.RIGHT
	var control: Vector2 = middle + outward.normalized() * chord.length() * family.arc_bulge
	var a: Vector2 = from.lerp(control, weight)
	var b: Vector2 = control.lerp(to, weight)
	return a.lerp(b, weight)


func _track_attack(fighter: FighterState, pose: RigPose, guard_angle: float, guard_grip: Vector2) -> void:
	var key: int = -1
	if fighter.is_attacking() and fighter.move != null:
		key = fighter.move.get_instance_id() * 8 + fighter.chain_index
	if key == _attack_key:
		return
	_attack_key = key
	var started: bool = pose.grip != Vector2.ZERO and pose.pelvis != Vector2.ZERO
	_from_angle = pose.blade_angle if started else guard_angle
	_from_grip = ArmGeometry.to_body(pose.grip, pose) if started else guard_grip
	if _from_grip.length() > MAX_FROM_REACH:
		_from_grip = guard_grip


func _cast(fighter: FighterState, pose: RigPose) -> Vector2:
	var power: PowerData = fighter.power
	if power == null:
		return Vector2.ZERO
	var progress: float = clampf(float(fighter.power_ticks) / maxf(power.startup_ticks(), 1.0), 0.0, 1.0)
	if fighter.power_phase == FighterState.Phase.RECOVERY:
		progress = 1.0 - clampf(float(fighter.power_ticks) / maxf(power.recovery_ticks(), 1.0), 0.0, 1.0)
	elif fighter.power_phase == FighterState.Phase.ACTIVE:
		progress = 1.0
	pose.open_hand = true
	var tremor: Vector2 = Vector2(sin(time * 41.0), cos(time * 37.0)) * TREMOR if fighter.state == FighterState.State.CHANNELING else Vector2.ZERO
	match power.kind:
		PowerData.Kind.SINGULARITY:
			pose.off_hand = RELAXED_HAND.lerp(POWER_VFX.singularity_cup_hand, progress)
			pose.grip = pose.grip.lerp(POWER_VFX.singularity_cup_grip, progress)
			pose.blade_angle = lerpf(pose.blade_angle, INVOKE_ANGLE, progress)
			return Vector2(4.0 * progress, -6.0 * progress)
		PowerData.Kind.HIGHER_INSTINCT:
			pose.off_hand = RELAXED_HAND.lerp(SELF_HAND, progress)
			pose.grip = pose.grip.lerp(INVOKE_HAND, progress * 0.3)
			pose.blade_angle = lerpf(pose.blade_angle, INVOKE_ANGLE, progress)
			return Vector2(4.0 * progress, -4.0 * progress)
		PowerData.Kind.REPULSE:
			return _repulse(fighter, pose)
		PowerData.Kind.PULL:
			return _pull(fighter, pose)
		PowerData.Kind.STORM, PowerData.Kind.MASS_TELEKINESIS:
			pose.off_hand = RELAXED_HAND.lerp(INVOKE_HAND, progress) + tremor
			pose.grip = pose.grip.lerp(Vector2(10.0, -10.0), progress)
			pose.blade_angle = lerpf(pose.blade_angle, INVOKE_ANGLE, progress)
			return Vector2(0.0, -6.0 * progress)
		PowerData.Kind.FRACTURE:
			pose.off_hand = RELAXED_HAND.lerp(GROUND_HAND, progress)
			pose.grip = pose.grip.lerp(CAST_GRIP, progress)
			pose.blade_angle = lerpf(pose.blade_angle, CAST_ANGLE, progress)
			return Vector2(26.0 * progress, 30.0 * progress)
		PowerData.Kind.HEAL, PowerData.Kind.FOCUS, PowerData.Kind.WRATH, PowerData.Kind.SANCTUARY, PowerData.Kind.ARSENAL:
			pose.off_hand = RELAXED_HAND.lerp(SELF_HAND, progress)
			pose.blade_angle = lerpf(pose.blade_angle, INVOKE_ANGLE, progress * 0.6)
			return Vector2(4.0 * progress, 0.0)
	pose.off_hand = RELAXED_HAND.lerp(CAST_HAND, progress) + tremor
	pose.grip = pose.grip.lerp(CAST_GRIP, progress)
	pose.blade_angle = lerpf(pose.blade_angle, CAST_ANGLE, progress)
	return Vector2(4.0 * progress, 10.0 * progress)


func _repulse(fighter: FighterState, pose: RigPose) -> Vector2:
	var power: PowerData = fighter.power
	pose.open_hand = true
	pose.grip = pose.grip.lerp(CAST_GRIP, 0.7)
	pose.blade_angle = lerpf(pose.blade_angle, CAST_ANGLE, 0.7)
	if fighter.power_phase == FighterState.Phase.STARTUP:
		var draw: float = ease(clampf(float(fighter.power_ticks) / maxf(power.startup_ticks(), 1.0), 0.0, 1.0), 0.6)
		pose.off_hand = RELAXED_HAND.lerp(REPULSE_DRAW_HAND, draw)
		pose.back_foot.x -= 6.0 * draw
		return Vector2(6.0 * draw, -6.0 * draw)
	var released: float = clampf(float(fighter.power_ticks) / maxf(power.recovery_ticks(), 1.0), 0.0, 1.0)
	var settle: float = smoothstep(REPULSE_HOLD, 1.0, released)
	pose.off_hand = REPULSE_PALM_HAND.lerp(RELAXED_HAND, settle)
	pose.back_foot.x -= 12.0 * (1.0 - settle)
	_body_shift = -REPULSE_RECOIL * (1.0 - settle)
	return Vector2(8.0 * (1.0 - settle), -10.0 * (1.0 - settle))


func _pull(fighter: FighterState, pose: RigPose) -> Vector2:
	var power: PowerData = fighter.power
	pose.grip = pose.grip.lerp(CAST_GRIP, 0.7)
	pose.blade_angle = lerpf(pose.blade_angle, CAST_ANGLE, 0.7)
	if fighter.power_phase == FighterState.Phase.STARTUP:
		var reach: float = ease(clampf(float(fighter.power_ticks) / maxf(power.startup_ticks(), 1.0), 0.0, 1.0), 0.6)
		pose.off_hand = RELAXED_HAND.lerp(CAST_HAND, reach)
		pose.open_hand = true
		return Vector2(4.0 * reach, 12.0 * reach)
	var pulled: float = clampf(float(fighter.power_ticks) / maxf(power.recovery_ticks(), 1.0), 0.0, 1.0)
	var yank: float = ease(minf(pulled / PULL_HOLD, 1.0), 0.4)
	var settle: float = smoothstep(PULL_HOLD, 1.0, pulled)
	pose.off_hand = CAST_HAND.lerp(PULL_CLAW_HAND, yank).lerp(RELAXED_HAND, settle)
	pose.open_hand = false
	pose.back_foot.x -= 10.0 * (1.0 - settle)
	_body_shift = -6.0 * yank * (1.0 - settle)
	return Vector2(6.0 * (1.0 - settle), -14.0 * yank * (1.0 - settle))


func _projected_cut(fighter: FighterState, pose: RigPose) -> Vector2:
	var move: MoveData = fighter.move
	if fighter.move_phase == FighterState.Phase.STARTUP:
		var progress: float = clampf(float(fighter.phase_ticks) / maxf(move.startup_ticks(), 1.0), 0.0, 1.0)
		if fighter.chain_index > 0:
			return _cleave_rewind(progress, pose)
		if progress < CLEAVE_WINDUP_SHARE:
			var lift: float = ease(progress / CLEAVE_WINDUP_SHARE, 0.5)
			pose.grip = pose.grip.lerp(CLEAVE_HIGH_GRIP, lift)
			pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(pose.blade_angle), deg_to_rad(CLEAVE_HIGH_ANGLE), lift))
			pose.back_foot.x -= 8.0 * lift
			return Vector2(2.0 * lift, -10.0 * lift)
		return _cleave_swing((progress - CLEAVE_WINDUP_SHARE) / (1.0 - CLEAVE_WINDUP_SHARE), pose)
	var settle: float = 0.0
	if fighter.move_phase == FighterState.Phase.RECOVERY:
		settle = smoothstep(CLEAVE_HOLD, 1.0, float(fighter.phase_ticks) / maxf(move.recovery_ticks(), 1.0))
	pose.grip = CLEAVE_FLOOR_GRIP.lerp(pose.grip, settle)
	pose.blade_angle = rad_to_deg(lerp_angle(deg_to_rad(CLEAVE_FLOOR_ANGLE), deg_to_rad(pose.blade_angle), settle))
	pose.front_foot.x += 14.0 * (1.0 - settle)
	pose.trail = fighter.move_phase == FighterState.Phase.ACTIVE
	return Vector2(22.0 * (1.0 - settle), 26.0 * (1.0 - settle))


func _shot(fighter: FighterState, pose: RigPose) -> Vector2:
	if fighter.draws_sidearm():
		return _holster_shot(fighter, pose)
	var move: MoveData = fighter.move
	var aim: float = 1.0
	var kick: float = 0.0
	if fighter.move_phase == FighterState.Phase.STARTUP:
		aim = ease(clampf(float(fighter.phase_ticks) / maxf(move.startup_ticks(), 1.0), 0.0, 1.0), 0.5)
	elif fighter.move_phase == FighterState.Phase.RECOVERY:
		var settle: float = clampf(float(fighter.phase_ticks) / maxf(move.recovery_ticks(), 1.0), 0.0, 1.0)
		aim = 1.0 - smoothstep(0.5, 1.0, settle)
		kick = 1.0 - smoothstep(0.0, 0.3, settle)
	else:
		kick = 1.0
	if character.weapon.sidearm == WeaponData.Sidearm.HILT_EMITTER:
		pose.grip = pose.grip.lerp(SHOT_GRIP, aim) + Vector2(-SHOT_KICK * kick, 0.0)
		pose.blade_angle = lerpf(pose.blade_angle, SHOT_BLADE_ANGLE, aim)
		return Vector2(-2.0 * kick, 0.0)
	pose.off_hand = RELAXED_HAND.lerp(SHOT_HAND, aim) + Vector2(-SHOT_KICK * kick, -SHOT_KICK * 0.5 * kick)
	pose.sidearm_raise = aim
	pose.grip = pose.grip.lerp(SHOT_LOWERED_GRIP, aim)
	pose.blade_angle = lerpf(pose.blade_angle, SHOT_LOWERED_ANGLE, aim)
	pose.open_hand = false
	return Vector2(-2.0 * kick, 0.0)


func _holster_shot(fighter: FighterState, pose: RigPose) -> Vector2:
	pose.sidearm_active = true
	var blaster: BlasterData = fighter.carried_blaster()
	var progress: float = 1.0
	var reach: float = 1.0
	var returning: bool = false
	if fighter.move_phase == FighterState.Phase.STARTUP:
		progress = clampf(float(fighter.phase_ticks) / blaster.draw_ticks(), 0.0, 1.0)
	elif fighter.move_phase == FighterState.Phase.RECOVERY:
		returning = fighter.phase_ticks >= fighter.move.recovery_ticks()
		progress = 1.0 - clampf(float(fighter.phase_ticks - fighter.move.recovery_ticks()) / blaster.holster_ticks(), 0.0, 1.0)
	var drawn: float = smoothstep(0.3, 1.0, progress)
	reach = smoothstep(0.0, 0.3, progress)
	var direction: Vector2 = pose.blade_direction()
	var hilt_hand: Vector2 = pose.grip - direction * family.back_hand_spacing
	var anchor: Vector2 = blaster.reach_anchor()
	var aim: Vector2 = Vector2(12.0, -28.0) if blaster.two_handed() else Vector2(30.0, -28.0)
	pose.off_hand = hilt_hand.lerp(anchor, reach).lerp(aim, drawn)
	pose.sidearm_draw = drawn
	pose.sidearm_raise = drawn
	pose.sidearm_angle = lerp_angle(deg_to_rad(blaster.carry_angle), 0.0, drawn)
	pose.hand_spacing = 0.0
	var grip: Vector2 = Vector2(30.0, -28.0) if blaster.two_handed() else SHOT_LOWERED_GRIP
	pose.grip = pose.grip.lerp(grip, drawn)
	pose.blade_angle = lerpf(pose.blade_angle, 85.0 if blaster.two_handed() else SHOT_LOWERED_ANGLE, drawn)
	var since_shot: int = maxi(Ticks.from_seconds(fighter.move.shot_interval), 1) - fighter.bolt_ticks
	if fighter.move_phase == FighterState.Phase.ACTIVE and since_shot < 3:
		pose.off_hand.x -= SHOT_KICK * (1.0 - float(since_shot) / 3.0)
	pose.open_hand = false
	if returning and progress <= 0.0:
		pose.off_hand = RELAXED_HAND
	return Vector2.ZERO


func _raise_sidearm(fighter: FighterState, pose: RigPose) -> void:
	var move: MoveData = fighter.move
	if move == null or move.bolt == null or move.technique_style == MoveData.TechniqueStyle.SHOT:
		return
	if character.weapon.sidearm != WeaponData.Sidearm.BLASTER:
		return
	var aim: float = 0.0
	match fighter.move_phase:
		FighterState.Phase.STARTUP:
			aim = smoothstep(0.4, 1.0, float(fighter.phase_ticks) / maxf(move.startup_ticks(), 1.0))
		FighterState.Phase.ACTIVE:
			aim = 1.0
		FighterState.Phase.RECOVERY:
			aim = 1.0 - smoothstep(0.2, 0.8, float(fighter.phase_ticks) / maxf(move.recovery_ticks(), 1.0))
	if aim <= 0.0:
		return
	pose.off_hand = RELAXED_HAND.lerp(SHOT_HAND, aim)
	pose.sidearm_raise = aim


func _cleave_rewind(progress: float, pose: RigPose) -> Vector2:
	var rewind: float = 1.0 - CLEAVE_WINDUP_SHARE
	if progress < rewind:
		var lift: float = ease(progress / rewind, 0.5)
		pose.grip = CLEAVE_FLOOR_GRIP.lerp(CLEAVE_HIGH_GRIP, lift)
		pose.blade_angle = lerpf(CLEAVE_FLOOR_ANGLE, CLEAVE_HIGH_ANGLE + 360.0, lift)
		pose.trail = true
		return Vector2(22.0 * (1.0 - lift), 26.0 * (1.0 - lift) - 10.0 * lift)
	return _cleave_swing((progress - rewind) / CLEAVE_WINDUP_SHARE, pose)


func _cleave_swing(amount: float, pose: RigPose) -> Vector2:
	var swing: float = clampf(amount, 0.0, 1.0)
	pose.grip = _arc(CLEAVE_HIGH_GRIP, CLEAVE_FLOOR_GRIP, swing)
	pose.blade_angle = lerpf(CLEAVE_HIGH_ANGLE, CLEAVE_FLOOR_ANGLE, swing)
	pose.trail = true
	pose.front_foot.x += 14.0 * swing
	return Vector2(22.0 * swing, lerpf(-10.0, 26.0, swing))


func _is_last_chain(fighter: FighterState) -> bool:
	return fighter.move.kind == MoveData.Kind.LIGHT and fighter.chain_index == character.light_chain.size() - 1


func _dodge(fighter: FighterState, pose: RigPose) -> Vector2:
	var toward: bool = fighter.dodge_direction == fighter.facing
	match fighter.dodge_kind:
		FighterState.DodgeKind.GROUND:
			if family.roll_on_dodge:
				var duration: float = 0.28
				pose.spin = TAU * clampf(Ticks.to_seconds(fighter.state_ticks) / duration, 0.0, 1.0) * (1.0 if toward else -1.0)
			return Vector2(16.0, 22.0 if toward else -20.0)
		FighterState.DodgeKind.AIR:
			_tuck(pose, 0.6)
			return Vector2(0.0, 28.0)
		FighterState.DodgeKind.DASH:
			return Vector2(14.0, 26.0 if toward else -18.0)
		FighterState.DodgeKind.EVADE:
			var entry: float = ease(clampf((fighter.state_ticks + 1.0) / EVADE_ENTRY_TICKS, 0.0, 1.0), 0.4)
			afterimage = fighter.evade_succeeded
			return _evade_pose(fighter.evade_streak, entry, pose)
		FighterState.DodgeKind.SPIN:
			var travel: float = clampf(float(fighter.state_ticks) / maxf(DodgeState.spin_travel_ticks(COMBAT), 1.0), 0.0, 1.0)
			var low: float = 1.0 if travel < 1.0 else 1.0 - clampf(float(fighter.state_ticks - DodgeState.spin_travel_ticks(COMBAT)) / maxf(Ticks.from_seconds(COMBAT.spin_dodge_recovery), 1.0), 0.0, 1.0)
			pose.turn = PI * smoothstep(0.0, 1.0, travel) if travel < 1.0 else 0.0
			pose.grip = SPIN_DODGE_GRIP
			pose.blade_angle = SPIN_DODGE_ANGLE
			_tuck(pose, 0.35 * low)
			afterimage = travel < 1.0
			return Vector2(20.0 * low, 18.0 * low)
	return Vector2.ZERO


static func evade_pose_for(streak: int) -> Vector3:
	if streak <= 0:
		return EVADE_POSES[0]
	return EVADE_POSES[1 + (streak - 1) % (EVADE_POSES.size() - 1)]


func _place_off_hand(fighter: FighterState, pose: RigPose) -> void:
	var direction: Vector2 = pose.blade_direction()
	if fighter.sidearm_guard_ticks > 0 and fighter.carried_blaster() != null:
		var blaster: BlasterData = fighter.carried_blaster()
		var returning: float = 1.0 - float(fighter.sidearm_guard_ticks) / blaster.holster_ticks()
		pose.off_hand = pose.pelvis + blaster.carry_anchor.lerp(pose.grip - pose.pelvis - direction * family.back_hand_spacing, smoothstep(0.0, 1.0, returning))
		return
	if character.weapon.kind == WeaponData.Kind.LANCE:
		pose.hand_spacing = WeaponPoseProfile.for_weapon(character.weapon).hand_spacing
		pose.off_hand = pose.grip - direction * pose.hand_spacing
		return
	if _holds_two_blades():
		pose.off_hand = family.off_guard_hand + pose.pelvis
		return
	if character.weapon.kind == WeaponData.Kind.STAFF:
		pose.hand_spacing = WeaponPoseProfile.for_weapon(character.weapon).hand_spacing
		pose.off_hand = pose.grip - direction * pose.hand_spacing
	elif character.weapon.hands >= 2:
		pose.hand_spacing = minf(family.back_hand_spacing, character.weapon.hilt_length * 0.5)
		pose.off_hand = pose.grip - direction * family.back_hand_spacing
	else:
		var armed: bool = character.weapon.sidearm == WeaponData.Sidearm.BLASTER
		pose.off_hand = (family.sidearm_hand if armed else family.free_hand) + pose.pelvis + Vector2(sin(time * 1.1) * 1.5, 0.0)
		if fighter.state == FighterState.State.WALKING:
			pose.off_hand = (family.walk_sidearm_hand if armed else family.walk_free_hand) + pose.pelvis + Vector2(sin(walk_phase) * family.sway, 0.0)


func _holds_two_blades() -> bool:
	return character.weapon.kind == WeaponData.Kind.DUAL


func _place_second_blade(fighter: FighterState, pose: RigPose, off_free: bool) -> void:
	var sway: float = sin(time * 1.7 + 1.3) * family.sway * 2.0
	pose.off_blade_angle = family.off_guard_angle + sway
	if fighter.state == FighterState.State.BLOCKING and guard.active:
		_place_guard_blades(pose)
		return
	if not fighter.is_attacking() or fighter.move == null or off_free:
		return
	var move: MoveData = fighter.move
	match move.blade_hand:
		MoveData.BladeHand.OFF:
			_strike_with_off(pose)
		MoveData.BladeHand.BOTH:
			_strike_with_both(fighter, pose, move)
		MoveData.BladeHand.CROSS:
			_strike_crossed(fighter, pose, move)
		MoveData.BladeHand.FOLLOW:
			_strike_then_follow(fighter, pose, move)
		_:
			_sway_off_blade(fighter, pose, move)


func _sway_off_blade(fighter: FighterState, pose: RigPose, move: MoveData) -> void:
	var swing: float = _progress(fighter, move) if fighter.move_phase == FighterState.Phase.ACTIVE else 0.0
	pose.off_hand += Vector2(-OFF_SWAY * swing, OFF_SWAY * 0.5 * swing)
	pose.off_blade_angle = family.off_guard_angle + OFF_SWING * swing


func _strike_with_off(pose: RigPose) -> void:
	pose.off_hand = pose.grip + Vector2(-2.0, 4.0)
	pose.off_blade_angle = pose.blade_angle
	pose.off_trail = pose.trail
	pose.grip = _guard_grip + pose.pelvis + Vector2(-OFF_SWAY, -OFF_SWAY)
	pose.blade_angle = _guard_angle - OFF_SWING * 0.5
	pose.trail = false


func _strike_with_both(fighter: FighterState, pose: RigPose, move: MoveData) -> void:
	var weight: float = _strike_weight(fighter, move)
	var sweep: float = signf(move.blade_angle_strike - move.blade_angle_windup)
	pose.off_hand = pose.off_hand.lerp(pose.grip + family.both_hand_offset, weight)
	pose.off_blade_angle = _blend_angle(pose.off_blade_angle, pose.blade_angle - sweep * family.both_blade_lag, weight)
	pose.off_trail = pose.trail


func _strike_crossed(fighter: FighterState, pose: RigPose, move: MoveData) -> void:
	var weight: float = _strike_weight(fighter, move)
	var mirrored_height: float = 2.0 * (pose.pelvis.y + family.cross_height) - pose.grip.y
	pose.off_hand = pose.off_hand.lerp(Vector2(pose.grip.x + family.both_hand_offset.x, mirrored_height), weight)
	pose.off_blade_angle = _blend_angle(pose.off_blade_angle, -pose.blade_angle, weight)
	pose.off_trail = pose.trail


func _strike_then_follow(fighter: FighterState, pose: RigPose, move: MoveData) -> void:
	if fighter.move_phase != FighterState.Phase.RECOVERY:
		_sway_off_blade(fighter, pose, move)
		return
	var beat: float = _progress(fighter, move) / family.off_follow_share
	if beat >= 1.0:
		return
	var reach: float = sin(beat * PI)
	pose.off_hand = pose.off_hand.lerp(pose.pelvis + family.off_follow_hand, reach)
	var cut: float = lerpf(family.off_follow_angles.x, family.off_follow_angles.y, beat)
	pose.off_blade_angle = _blend_angle(pose.off_blade_angle, cut, reach)
	pose.off_trail = reach > 0.25


func _strike_weight(fighter: FighterState, move: MoveData) -> float:
	match fighter.move_phase:
		FighterState.Phase.STARTUP:
			return smoothstep(0.0, 0.7, _progress(fighter, move))
		FighterState.Phase.RECOVERY:
			return 1.0 - smoothstep(family.recover_share * 0.6, 1.0, _progress(fighter, move))
	return 1.0


func _blend_angle(from: float, to: float, weight: float) -> float:
	return rad_to_deg(lerp_angle(deg_to_rad(from), deg_to_rad(to), weight))


func _reset_guard_hand() -> void:
	guard_hand = GuardHand.MAIN
	_guard_threat_id = 0
	_guard_blows = 0
	_guard_off_weight = 0.0
	_guard_cross_weight = 0.0


func _choose_guard_hand(move: MoveData) -> void:
	if not _holds_two_blades() or move.get_instance_id() == _guard_threat_id:
		return
	_guard_threat_id = move.get_instance_id()
	guard_hand = _guard_hand_for(move)


func _guard_hand_for(move: MoveData) -> GuardHand:
	if move.is_heavy():
		return GuardHand.BOTH
	match family.block_light_guard:
		MotionFamily.LightGuard.OFF:
			return GuardHand.OFF
		MotionFamily.LightGuard.ALTERNATE:
			return GuardHand.OFF if block_line == MoveData.Cut.RISING or _guard_blows % 2 == 1 else GuardHand.MAIN
	return GuardHand.MAIN


func _place_guard_blades(pose: RigPose) -> void:
	var step: float = 1.0 - exp(-family.block_frequency * guard.delta)
	var aimed: bool = guard.has_live
	_guard_off_weight = lerpf(_guard_off_weight, 1.0 if guard_hand == GuardHand.OFF and aimed else 0.0, step)
	_guard_cross_weight = lerpf(_guard_cross_weight, 1.0 if guard_hand == GuardHand.BOTH else 0.0, step)
	var recoil: Vector2 = guard.spring_offset()
	if _guard_cross_weight > GUARD_BLEND_FLOOR:
		_cross_guard_blades(pose, _guard_cross_weight)
	if _guard_off_weight > GUARD_BLEND_FLOOR:
		_guard_with_off(pose, _guard_off_weight, recoil)


func _cross_guard_blades(pose: RigPose, weight: float) -> void:
	var torso: float = pose.torso_angle
	var main: Vector2 = Vector2.from_angle(deg_to_rad(pose.blade_angle) - torso)
	var weapon: WeaponData = character.weapon
	var cross_point: Vector2 = (pose.grip - pose.pelvis) + main * (weapon.blade_length * family.block_blade_share + weapon.hilt_length * 0.5)
	var depth: float = _off_blade_depth()
	var spread: float = deg_to_rad(family.block_cross_angle)
	var first: Vector2 = cross_point - main.rotated(spread) * depth
	var second: Vector2 = cross_point - main.rotated(-spread) * depth
	var hand: Vector2 = _within_off_reach(first if first.x < second.x else second)
	pose.off_hand = pose.off_hand.lerp(pose.pelvis + hand, weight)
	pose.off_blade_angle = _blend_angle(pose.off_blade_angle, rad_to_deg((cross_point - hand).angle() + torso), weight)


func _guard_with_off(pose: RigPose, weight: float, recoil: Vector2) -> void:
	var hand: Vector2 = _within_off_reach(guard.in_envelope(guard.intercept - guard.upright * _off_blade_depth()))
	pose.off_hand = pose.off_hand.lerp(pose.pelvis + hand + recoil, weight)
	var angle: float = (guard.intercept - hand).angle() + pose.torso_angle
	pose.off_blade_angle = _blend_angle(pose.off_blade_angle, rad_to_deg(angle), weight)
	var rest: Vector2 = pose.pelvis + _guard_grip + family.block_grip_offset + recoil
	pose.grip = pose.grip.lerp(rest, weight)
	pose.blade_angle = _blend_angle(pose.blade_angle, _guard_angle + family.block_angle_offset, weight)


func _off_blade_depth() -> float:
	return character.weapon.second_blade_length * family.block_blade_share + WeaponPoseProfile.dual().second_hilt * 0.5


func _within_off_reach(hand: Vector2) -> Vector2:
	var art: FighterArt = character.art
	var shoulder: Vector2 = Vector2.UP * art.dim("torso_length") + FighterAnatomy.of(character.anatomy).shoulder_back_fallback
	var radius: float = (art.dim("upper_arm") + art.dim("forearm")) * family.arm_reach
	return shoulder + (hand - shoulder).limit_length(radius)


func _visual_phase(fighter: FighterState, move: MoveData) -> FighterState.Phase:
	if move.technique_style == MoveData.TechniqueStyle.THROW:
		return fighter.move_phase
	if fighter.move_phase == FighterState.Phase.STARTUP and _progress(fighter, move) >= family.release_start:
		return FighterState.Phase.ACTIVE
	return fighter.move_phase


func _visual_progress(fighter: FighterState, move: MoveData) -> float:
	var progress: float = _progress(fighter, move)
	if move.technique_style == MoveData.TechniqueStyle.THROW:
		return progress
	if fighter.move_phase == FighterState.Phase.STARTUP:
		if progress < family.release_start:
			return progress / family.release_start
		return (progress - family.release_start) / (1.0 - family.release_start) * family.contact_swing
	if fighter.move_phase == FighterState.Phase.ACTIVE:
		return lerpf(family.contact_swing, 1.0, progress)
	return progress


static func _progress(fighter: FighterState, move: MoveData) -> float:
	var length: int = 1
	var own: bool = move == fighter.move
	match fighter.move_phase:
		FighterState.Phase.STARTUP:
			length = fighter.move_startup_ticks() if own else move.startup_ticks()
		FighterState.Phase.ACTIVE:
			length = move.active_ticks()
		FighterState.Phase.RECOVERY:
			length = move.recovery_ticks()
			if own:
				length = fighter.recovery_cut if fighter.recovery_cut >= 0 else fighter.move_recovery_ticks()
	return clampf(float(fighter.phase_ticks) / maxf(length, 1.0), 0.0, 1.0)


func _instinct_evade(pose: RigPose) -> Vector2:
	var progress: float = 1.0 - instinct_hold_left / maxf(POWER_VFX.instinct_hold_time, 0.001)
	var pulse: float = instinct_envelope(progress)
	afterimage = pulse > EVADE_TRAIL_WEIGHT
	pose.blade_angle += EVADE_BLADE_LIFT * 0.5 * pulse
	match instinct_hold_motion:
		FighterState.InstinctMotion.LEAN:
			_body_shift -= POWER_VFX.instinct_shift * pulse
			pose.grip += Vector2(-POWER_VFX.instinct_shift, 0.0) * pulse
			return Vector2(0.0, -POWER_VFX.instinct_lean * pulse)
		FighterState.InstinctMotion.STEP_BACK:
			_body_shift -= POWER_VFX.instinct_step * pulse
			pose.back_foot.x -= POWER_VFX.instinct_step * pulse
			pose.front_foot.y -= POWER_VFX.instinct_step * pulse * 0.3
			return Vector2(4.0 * pulse, -POWER_VFX.instinct_lean * pulse * 0.5)
		FighterState.InstinctMotion.TURN:
			pose.turn = pulse
			pose.grip += Vector2(-POWER_VFX.instinct_shift, 0.0) * pulse
			return Vector2(0.0, -POWER_VFX.instinct_lean * pulse * 0.25)
		FighterState.InstinctMotion.SLIDE:
			_body_shift -= POWER_VFX.instinct_shift * pulse
			pose.front_foot.x += POWER_VFX.instinct_slide * pulse
			pose.back_foot.x -= POWER_VFX.instinct_step * pulse
			return Vector2(POWER_VFX.instinct_slide * pulse, -POWER_VFX.instinct_lean * pulse * 0.6)
	return Vector2.ZERO


static func instinct_envelope(progress: float) -> float:
	var rise: float = ease(clampf(progress / POWER_VFX.instinct_hold_rise, 0.0, 1.0), 0.35)
	var fall: float = 1.0 - smoothstep(POWER_VFX.instinct_hold_release, 1.0, progress)
	return minf(rise, fall)
