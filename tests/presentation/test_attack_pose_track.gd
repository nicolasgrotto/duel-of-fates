extends TestCase

const TRACKED_MOVES: Dictionary = {
	"awakened_shadow": ["awakened_shadow_forward_heavy"],
	"bastion": ["bastion_forward_heavy"],
	"forge": ["forge_forward_heavy"],
	"heron": ["heron_forward_heavy"],
	"lance": ["lance_forward_heavy"],
	"reaper": ["reaper_forward_heavy"],
	"shadow": ["shadow_forward_heavy"],
	"wasp": ["wasp_light_5"],
}


func _scissor_fighter(phase: FighterState.Phase, tick: int) -> FighterState:
	var data: CharacterData = CharacterRoster.character(&"wasp")
	var move: MoveData = data.light_chain[data.light_chain.size() - 1]
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, data, DuelFixture.CONFIG)
	fighter.state = FighterState.State.ATTACKING
	fighter.move = move
	fighter.chain_index = data.light_chain.size() - 1
	fighter.move_phase = phase
	fighter.phase_ticks = tick
	return fighter


func _solve(fighter: FighterState) -> RigPose:
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(fighter.character, fighter.character.art)
	var pose: RigPose = RigPose.new()
	solver.solve(fighter, fighter, pose)
	return pose


func test_only_approved_signature_moves_carry_a_track() -> void:
	for id in CharacterRoster.IDS + CharacterRoster.VARIANTS:
		var data: CharacterData = CharacterRoster.character(id)
		var moves: Array[MoveData] = []
		moves.append_array(data.light_chain)
		for move in [data.heavy, data.forward_heavy, data.counter, data.technique_forward, data.technique_back, data.technique_air]:
			if move != null:
				moves.append(move)
		var tracked: Array = []
		for move in moves:
			if move.pose_track != null and not tracked.has(String(move.id)):
				tracked.append(String(move.id))
		assert_eq(tracked, TRACKED_MOVES.get(String(id), []), String(id))


func test_the_shared_disengage_carries_its_track() -> void:
	assert_true(BladeLockConfig.DISENGAGE_MOVE.pose_track != null)


func test_phase_time_counts_whole_phases() -> void:
	assert_almost(PoseSolver.phase_time(_scissor_fighter(FighterState.Phase.STARTUP, 0), _scissor_fighter(FighterState.Phase.STARTUP, 0).move), 0.0, 0.0001)
	var active: FighterState = _scissor_fighter(FighterState.Phase.ACTIVE, 0)
	assert_almost(PoseSolver.phase_time(active, active.move), 1.0, 0.0001)
	var recovery: FighterState = _scissor_fighter(FighterState.Phase.RECOVERY, 0)
	assert_almost(PoseSolver.phase_time(recovery, recovery.move), 2.0, 0.0001)


func test_scissor_reaches_its_crossed_key_at_the_end_of_active() -> void:
	var fighter: FighterState = _scissor_fighter(FighterState.Phase.RECOVERY, 0)
	var shut: PoseKey = fighter.move.pose_track.keys[3]
	var pose: RigPose = _solve(fighter)
	assert_almost(pose.blade_angle, shut.blade_angle, 0.01)
	assert_almost(wrapf(pose.off_blade_angle - shut.off_blade_angle, -180.0, 180.0), 0.0, 0.01)


func test_scissor_trails_only_while_active() -> void:
	assert_false(_solve(_scissor_fighter(FighterState.Phase.STARTUP, 3)).trail)
	assert_true(_solve(_scissor_fighter(FighterState.Phase.ACTIVE, 2)).trail)
	assert_false(_solve(_scissor_fighter(FighterState.Phase.RECOVERY, 3)).trail)


func test_the_colossus_charge_loads_over_the_shoulder_and_cuts_down_while_active() -> void:
	var track: PoseTrack = CharacterRoster.character(&"bastion").forward_heavy.pose_track
	assert_true(is_same(track, CharacterRoster.character(&"forge").forward_heavy.pose_track), "both colossi share the charge")
	assert_lt(track.keys[0].blade_angle, -90.0, "the blade starts behind, over the shoulder")
	assert_lt(track.keys[0].time, 1.0)
	for key in track.keys:
		assert_eq(key.trail, key.time > 1.0 and key.time <= 2.0, "trail only on the active keys")
		assert_eq(key.twirl, 0.0, "no spin of the blade")
		assert_eq(key.turn, 0.0, "no pirouette")


func test_the_aggressor_rises_from_a_low_guard_to_a_high_finish() -> void:
	var track: PoseTrack = CharacterRoster.character(&"shadow").forward_heavy.pose_track
	assert_true(is_same(track, CharacterRoster.character(&"awakened_shadow").forward_heavy.pose_track), "both aggressors share the rising cut")
	var coiled: PoseKey = null
	var high: PoseKey = null
	for key in track.keys:
		if key.time <= 1.0:
			coiled = key
		elif key.time <= 2.0:
			high = key
		assert_eq(key.turn, 0.0, "no pirouette")
	assert_gt(coiled.blade_angle, 90.0, "the blade waits low behind at the end of the startup")
	assert_lt(high.blade_angle, -45.0, "the cut ends high at the end of the active")
	assert_lt(high.grip.y, coiled.grip.y, "the hands rise with the cut")


func test_the_reaper_spins_the_staff_so_both_blades_cross_the_hitbox_while_active() -> void:
	var data: CharacterData = CharacterResolver.resolve(CharacterRoster.character(&"reaper"))
	var move: MoveData = data.forward_heavy
	for key in move.pose_track.keys:
		assert_eq(key.turn, 0.0, "the staff spins, the body does not")
	var config: CombatConfig = DuelFixture.CONFIG
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, data, config)
	fighter.state = FighterState.State.HEAVY_ATTACK
	fighter.move = move
	fighter.move_phase = FighterState.Phase.ACTIVE
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	var pose: RigPose = RigPose.new()
	var geometry: WeaponPose = WeaponPose.new()
	var hitbox: Rect2 = CombatGeometry.hitbox(config, fighter, move).grow(12.0)
	var scale: float = data.art.dim("scale")
	var crossed: Array[bool] = [false, false]
	for tick in move.active_ticks():
		fighter.phase_ticks = tick
		solver.solve(fighter, fighter, pose)
		geometry.compute(data.weapon, pose)
		crossed[0] = crossed[0] or _segment_in(geometry.blade_base, geometry.tip(), scale, hitbox)
		crossed[1] = crossed[1] or _segment_in(geometry.second_base, geometry.second_base + geometry.second_direction * geometry.second_length, scale, hitbox)
	assert_true(crossed[0], "the first blade crosses the hitbox")
	assert_true(crossed[1], "the second blade crosses the hitbox")


func _segment_in(base: Vector2, tip: Vector2, scale: float, hitbox: Rect2) -> bool:
	for sample in 25:
		var point: Vector2 = base.lerp(tip, float(sample) / 24.0) * scale
		if hitbox.has_point(Vector2(point.x, -point.y)):
			return true
	return false
