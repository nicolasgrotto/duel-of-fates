extends TestCase

const ROOT: String = "res://data/characters"
const SETTLED_GUARD_TICKS: int = 20


func _characters() -> Array[CharacterData]:
	var characters: Array[CharacterData] = []
	for id in DirAccess.get_directories_at(ROOT):
		var path: String = "%s/%s/%s.tres" % [ROOT, id, id]
		if ResourceLoader.exists(path):
			var data: CharacterData = CharacterResolver.resolve(load(path) as CharacterData)
			if data.art != null:
				characters.append(data)
	return characters


func _check_reach(data: CharacterData, pose: RigPose, context: String) -> void:
	var length: float = data.art.dim("upper_arm") + data.art.dim("forearm")
	var radius: float = length * lerpf(data.family.arm_reach, data.family.arm_extension, pose.arm_extension)
	for front in [true, false]:
		var hand: Vector2 = pose.grip if front else pose.off_hand
		var shoulder: Vector2 = ArmGeometry.shoulder(pose, data.art, front)
		assert_true(shoulder.distance_to(hand) <= radius + 0.01, "%s %s arm %s" % [data.id, context, front])
		var hint: Vector2 = pose.front_elbow_hint if front else pose.back_elbow_hint
		var elbow: Vector2 = TwoBoneIk.solve(shoulder, hand, data.art.dim("upper_arm"), data.art.dim("forearm"), hint.rotated(pose.torso_angle))
		assert_almost(elbow.distance_to(hand), data.art.dim("forearm"), 0.02, "%s %s forearm %s" % [data.id, context, front])
	if pose.hand_spacing > 0.0:
		var geometry: WeaponPose = WeaponPose.new()
		geometry.compute(data.weapon, pose)
		var nearest: Vector2 = Geometry2D.get_closest_point_to_segment(pose.off_hand, geometry.hilt_from, geometry.hilt_to)
		assert_true(nearest.distance_to(pose.off_hand) < 0.01, "%s %s back hand on hilt" % [data.id, context])


func test_all_moves_keep_both_hands_within_reach_through_every_phase() -> void:
	for data in _characters():
		var fighter: FighterState = FighterState.new()
		fighter.setup(0, data, DuelFixture.CONFIG)
		var solver: PoseSolver = PoseSolver.new()
		solver.setup(data, data.art)
		var pose: RigPose = RigPose.new()
		var blended: RigPose = RigPose.new()
		solver.solve(fighter, fighter, blended)
		var moves: Array[MoveData] = data.light_chain.duplicate()
		moves.append_array([data.heavy, data.forward_heavy, data.counter, data.shove, data.aerial_light, data.aerial_heavy, data.technique_forward, data.technique_back, data.technique_air, BladeLockConfig.DISENGAGE_MOVE])
		if data.ability != null:
			moves.append(data.ability.move)
		for move in moves:
			if move == null:
				continue
			fighter.move = move
			fighter.chain_index = maxi(data.light_chain.find(move), 0)
			fighter.state = FighterState.State.HEAVY_ATTACK if move.is_heavy() else FighterState.State.ATTACKING
			fighter.on_ground = not move.is_aerial()
			for phase in [FighterState.Phase.STARTUP, FighterState.Phase.ACTIVE, FighterState.Phase.RECOVERY]:
				fighter.move_phase = phase
				var duration: int = move.startup_ticks() if phase == FighterState.Phase.STARTUP else move.active_ticks() if phase == FighterState.Phase.ACTIVE else move.recovery_ticks()
				for tick in duration:
					fighter.phase_ticks = tick
					solver.advance(Ticks.DELTA)
					solver.solve(fighter, fighter, pose)
					var context: String = "%s phase %d tick %d" % [move.id, phase, tick]
					_check_reach(data, pose, context)
					blended.blend_toward(pose, 0.35)
					ArmGeometry.constrain(blended, data)
					_check_reach(data, blended, "blended " + context)


func test_states_and_powers_keep_hands_reachable() -> void:
	for data in _characters():
		var fighter: FighterState = FighterState.new()
		fighter.setup(0, data, DuelFixture.CONFIG)
		var solver: PoseSolver = PoseSolver.new()
		solver.setup(data, data.art)
		var pose: RigPose = RigPose.new()
		for state in FighterState.State.values():
			fighter.state = state
			for tick in 24:
				fighter.state_ticks = tick
				solver.advance(Ticks.DELTA)
				solver.solve(fighter, fighter, pose)
				_check_reach(data, pose, "state %d tick %d" % [state, tick])
		for file in DirAccess.get_files_at("res://data/powers"):
			if not file.ends_with(".tres"):
				continue
			var power: PowerData = load("res://data/powers/" + file) as PowerData
			if power == null:
				continue
			fighter.power = power
			fighter.state = FighterState.State.CASTING
			for phase in [FighterState.Phase.STARTUP, FighterState.Phase.ACTIVE, FighterState.Phase.RECOVERY]:
				fighter.power_phase = phase
				for tick in 24:
					fighter.power_ticks = tick
					solver.solve(fighter, fighter, pose)
					_check_reach(data, pose, "power %s phase %d tick %d" % [power.id, phase, tick])


func test_guard_retargets_keep_every_family_reachable() -> void:
	for data in _characters():
		var fighter: FighterState = FighterState.new()
		fighter.setup(0, data, DuelFixture.CONFIG)
		fighter.state = FighterState.State.BLOCKING
		var solver: PoseSolver = PoseSolver.new()
		solver.setup(data, data.art)
		var pose: RigPose = RigPose.new()
		for attacker_data in _characters():
			var attacker: FighterState = FighterState.new()
			attacker.setup(1, attacker_data, DuelFixture.CONFIG)
			attacker.x = 80.0
			attacker.facing = -1
			attacker.state = FighterState.State.ATTACKING
			var moves: Array[MoveData] = attacker_data.light_chain.duplicate()
			moves.append_array([attacker_data.heavy, attacker_data.forward_heavy, attacker_data.counter, attacker_data.aerial_light, attacker_data.aerial_heavy, attacker_data.technique_forward, attacker_data.technique_back, attacker_data.technique_air])
			for move in moves:
				if move == null:
					continue
				attacker.move = move
				for tick in 12:
					attacker.phase_ticks = tick
					solver.guard.observe_segment(Vector2(80.0, -100.0), Vector2(-20.0, -30.0 - tick * 10.0))
					solver.advance(Ticks.DELTA)
					solver.solve(fighter, attacker, pose)
					_check_reach(data, pose, "guard %s %s" % [attacker_data.id, move.id])


func test_compact_guard_elbows_stay_low_and_hands_touch_rendered_hilts() -> void:
	for data in _characters():
		var fighter: FighterState = FighterState.new()
		fighter.setup(0, data, DuelFixture.CONFIG)
		var solver: PoseSolver = PoseSolver.new()
		solver.setup(data, data.art)
		var pose: RigPose = RigPose.new()
		var rig: FighterRig = FighterRig.new()
		rig.build(data, data.costumes[0])
		for tick in 30:
			solver.advance(Ticks.DELTA)
			solver.solve(fighter, fighter, pose)
			rig.apply(pose, 1, 0.0)
			for front in [true, false]:
				var elbow: Vector2 = rig.front_elbow if front else rig.back_elbow
				var shoulder: Vector2 = ArmGeometry.shoulder(pose, data.art, front)
				if data.guard_angle > -100.0:
					assert_true((elbow - shoulder).rotated(-pose.torso_angle).y > 0.0, "%s compact guard elbow %s" % [data.id, front])
				var side: String = "front" if front else "back"
				var hand: Vector2 = pose.grip if front else pose.off_hand
				assert_true((rig._bones["hand_" + side] as Bone2D).position.distance_to(hand) < 0.01, "%s visible hand %s" % [data.id, front])
		rig.free()


func test_body_coordinates_follow_the_torso_without_moving_shoulders() -> void:
	var data: CharacterData = DuelFixture.GUARDIAN.duplicate()
	data.family = data.family.duplicate()
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, data, DuelFixture.CONFIG)
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	var pose: RigPose = RigPose.new()
	for lean in [-24.0, 0.0, 32.0]:
		data.family.lean = lean
		solver.solve(fighter, fighter, pose)
		assert_true(ArmGeometry.to_body(pose.grip, pose).distance_to(data.guard_grip) < 0.01, "hand follows body frame")


func test_shared_grip_survives_large_blended_blade_rotations() -> void:
	var data: CharacterData = DuelFixture.GUARDIAN
	var pose: RigPose = RigPose.new()
	pose.hand_spacing = data.family.back_hand_spacing
	pose.grip = Vector2(80.0, -180.0)
	for angle in range(-180, 181, 6):
		pose.blade_angle = angle
		ArmGeometry.constrain(pose, data)
		_check_reach(data, pose, "rotating hilt %d" % angle)


func test_dodges_acrobatics_and_lock_pressure_keep_both_arms_reachable() -> void:
	for data in _characters():
		var fighter: FighterState = FighterState.new()
		fighter.setup(0, data, DuelFixture.CONFIG)
		var other: FighterState = FighterState.new()
		other.setup(1, DuelFixture.SHADOW, DuelFixture.CONFIG)
		other.x = 80.0
		var solver: PoseSolver = PoseSolver.new()
		solver.setup(data, data.art)
		var pose: RigPose = RigPose.new()
		fighter.state = FighterState.State.DODGING
		for kind in FighterState.DodgeKind.values():
			fighter.dodge_kind = kind
			fighter.on_ground = kind != FighterState.DodgeKind.AIR
			for direction in [-1, 1]:
				fighter.dodge_direction = direction
				for tick in 25:
					fighter.state_ticks = tick
					solver.solve(fighter, other, pose)
					_check_reach(data, pose, "dodge %d tick %d" % [kind, tick])
		fighter.state = FighterState.State.JUMPING
		fighter.on_ground = false
		for sample in 21:
			solver.flip_progress = sample / 20.0
			solver.solve(fighter, other, pose)
			_check_reach(data, pose, "double jump")
			solver.vault_progress = sample / 20.0
			solver.solve(fighter, other, pose)
			_check_reach(data, pose, "vault")
		fighter.state = FighterState.State.STAGGERED
		fighter.on_ground = true
		solver.reactions.start_tumble()
		for sample in 30:
			solver.solve(fighter, other, pose)
			_check_reach(data, pose, "tumble")
			solver.advance(Ticks.DELTA)
		fighter.state = FighterState.State.BLADE_LOCK
		for press in [false, true]:
			fighter.lock_press = press
			for presses in 5:
				fighter.lock_presses = presses
				solver.solve(fighter, other, pose)
				_check_reach(data, pose, "lock pressure")


func test_free_back_arm_hangs_below_the_shoulder_without_folding() -> void:
	for data in _characters():
		var fighter: FighterState = FighterState.new()
		fighter.setup(0, data, DuelFixture.CONFIG)
		var solver: PoseSolver = PoseSolver.new()
		solver.setup(data, data.art)
		var pose: RigPose = RigPose.new()
		var rig: FighterRig = FighterRig.new()
		rig.build(data, data.costumes[0])
		var length: float = data.art.dim("upper_arm") + data.art.dim("forearm")
		for state in [FighterState.State.IDLE, FighterState.State.WALKING]:
			fighter.state = state
			for tick in 30:
				solver.advance(Ticks.DELTA)
				solver.solve(fighter, fighter, pose)
				if pose.hand_spacing > 0.0:
					continue
				rig.apply(pose, 1, 0.0)
				var shoulder: Vector2 = ArmGeometry.to_body(ArmGeometry.shoulder(pose, data.art, false), pose)
				var hand: Vector2 = ArmGeometry.to_body(pose.off_hand, pose)
				var elbow: Vector2 = ArmGeometry.to_body(rig.back_elbow, pose)
				var context: String = "%s state %d" % [data.id, state]
				assert_true(hand.y > shoulder.y + length * 0.35, "%s free hand below shoulder" % context)
				assert_true(hand.distance_to(shoulder) > length * 0.65, "%s free arm not folded" % context)
				assert_true(elbow.y > shoulder.y, "%s free elbow below shoulder" % context)
		rig.free()


func test_the_hilt_axis_passes_through_the_grip_texel_of_the_hand() -> void:
	for id in ["guardian", "mirror", "corsair", "lynx", "holster", "bastion", "forge", "awakened_shadow", "wasp", "ember", "reaper", "lance"]:
		var data: CharacterData = CharacterRoster.character(StringName(id))
		var fighter: FighterState = FighterState.new()
		fighter.setup(0, data, DuelFixture.CONFIG)
		var solver: PoseSolver = PoseSolver.new()
		solver.setup(data, data.art)
		var pose: RigPose = RigPose.new()
		var rig: FighterRig = FighterRig.new()
		rig.build(data, data.costumes[0])
		for tick in 20:
			solver.advance(Ticks.DELTA)
			solver.solve(fighter, fighter, pose)
			rig.apply(pose, 1, 0.0)
		var hilt: PackedVector2Array = rig.hilt_segment()
		var hand: Vector2 = rig.to_global((rig._bones["hand_front"] as Bone2D).position)
		var axis: Vector2 = (hilt[1] - hilt[0]).normalized()
		var offset: Vector2 = hand - hilt[0]
		var distance: float = absf(offset.x * axis.y - offset.y * axis.x)
		assert_true(distance <= 1.0, "%s hilt axis %.2f px from the grip texel" % [id, distance])
		var texel: Vector2 = data.art.pivot("hand")
		var image: Image = (data.art.textures["hand"] as Texture2D).get_image()
		assert_true(_inside_fist(image, texel), "%s grip texel %s inside the fist" % [id, texel])
		rig.free()


func test_grip_precedence_adds_the_character_adjust_within_its_limit() -> void:
	var anatomy: FighterAnatomy = FighterAnatomy.new()
	anatomy.grip_adjust = Vector2(1.0, -1.5)
	assert_eq(anatomy.grip_offset(), Vector2(1.0, -1.5))
	anatomy.grip_adjust = Vector2(5.0, -3.0)
	assert_eq(anatomy.grip_offset(), Vector2(FighterAnatomy.GRIP_ADJUST_LIMIT, -FighterAnatomy.GRIP_ADJUST_LIMIT))
	assert_eq(FighterAnatomy.of(null).grip_offset(), Vector2.ZERO)
	var data: CharacterData = DuelFixture.GUARDIAN
	var profile: WeaponPoseProfile = WeaponPoseProfile.for_weapon(data.weapon)
	assert_true(profile.holds_back_hand(data.family.back_hand_spacing), "the family position stays inside the weapon range")


func _inside_fist(image: Image, texel: Vector2) -> bool:
	var x: int = int(floor(texel.x))
	var y: int = int(floor(texel.y))
	var row: bool = false
	var column: bool = false
	for step in image.get_width():
		row = row or (image.get_pixel(step, clampi(y, 0, image.get_height() - 1)).a > 0.0 and step < x) and _any_right(image, x, y)
	for step in image.get_height():
		column = column or image.get_pixel(clampi(x, 0, image.get_width() - 1), step).a > 0.0
	return row and column


func _any_right(image: Image, x: int, y: int) -> bool:
	for step in range(x, image.get_width()):
		if image.get_pixel(step, clampi(y, 0, image.get_height() - 1)).a > 0.0:
			return true
	return false


func test_the_back_hand_stays_on_the_hilt_while_the_grip_is_two_handed() -> void:
	for id in ["guardian", "holster", "bastion", "forge", "awakened_shadow", "lance", "reaper"]:
		var fixture: DuelFixture = DuelFixture.create(null, null, 7, [DuelFixture.character(StringName(id)), DuelFixture.SHADOW])
		fixture.skip_intro()
		fixture.place(40.0)
		var data: CharacterData = fixture.fighter(0).character
		var solver: PoseSolver = PoseSolver.new()
		solver.setup(data, data.art)
		var pose: RigPose = RigPose.new()
		var rig: FighterRig = FighterRig.new()
		rig.build(data, data.costumes[0])
		var linked: int = 0
		for tick in 180:
			if tick % 45 == 5:
				fixture.press(0, Intent.Command.LIGHT if tick % 90 == 5 else Intent.Command.HEAVY)
			fixture.step()
			solver.advance(Ticks.DELTA)
			solver.solve(fixture.fighter(0), fixture.fighter(1), pose)
			rig.apply(pose, 1, Ticks.DELTA)
			if pose.hand_spacing <= 0.0:
				continue
			linked += 1
			var hilt: PackedVector2Array = rig.hilt_segment()
			var hand: Vector2 = rig.to_global((rig._bones["hand_back"] as Bone2D).position)
			var axis: Vector2 = hilt[1] - hilt[0]
			var along: float = (hand - hilt[0]).dot(axis) / axis.length_squared()
			var past: float = maxf(maxf(-along, along - 1.0), 0.0) * axis.length()
			var across: float = absf((hand - hilt[0]).cross(axis.normalized()))
			assert_true(across <= 1.0 and past <= 1.0, "%s tick %d back hand %.2f px across and %.2f px past the hilt" % [id, tick, across, past])
		assert_gt(linked, 0, "%s holds the hilt with both hands at some point" % id)
		rig.free()


func _elbow_branch(rig: FighterRig, side: String) -> int:
	var shoulder: Vector2 = (rig._bones["upper_arm_" + side] as Bone2D).position
	var elbow: Vector2 = (rig._bones["forearm_" + side] as Bone2D).position
	var hand: Vector2 = (rig._bones["hand_" + side] as Bone2D).position
	return TwoBoneIk.branch(shoulder, hand, elbow)


func _free_branch(rig: FighterRig, side: String, data: CharacterData, pose: RigPose) -> int:
	var shoulder: Vector2 = (rig._bones["upper_arm_" + side] as Bone2D).position
	var hand: Vector2 = (rig._bones["hand_" + side] as Bone2D).position
	var hint: Vector2 = (pose.front_elbow_hint if side == "front" else pose.back_elbow_hint).rotated(pose.torso_angle)
	var elbow: Vector2 = TwoBoneIk.solve(shoulder, hand, data.art.dim("upper_arm"), data.art.dim("forearm"), hint)
	return TwoBoneIk.branch(shoulder, hand, elbow)


func _windup_flip(fighter: FighterState) -> bool:
	return fighter.is_attacking() and fighter.move_phase in [FighterState.Phase.STARTUP, FighterState.Phase.ACTIVE]


func _script_command(tick: int) -> int:
	match tick:
		150, 172, 230, 300:
			return Intent.Command.LIGHT
		260, 340:
			return Intent.Command.HEAVY
		380:
			return Intent.Command.DODGE
	return 0


func test_elbows_only_change_side_in_the_windup_of_a_strike() -> void:
	for id in ["wasp", "guardian", "shadow", "bastion", "heron", "forge", "mirror", "corsair", "reaper", "lance"]:
		var fixture: DuelFixture = DuelFixture.create(null, null, 7, [DuelFixture.character(StringName(id)), DuelFixture.SHADOW])
		fixture.skip_intro()
		fixture.place(60.0)
		var data: CharacterData = fixture.fighter(0).character
		var solver: PoseSolver = PoseSolver.new()
		solver.setup(data, data.art)
		var pose: RigPose = RigPose.new()
		var rig: FighterRig = FighterRig.new()
		rig.build(data, data.costumes[0])
		var last: Dictionary = {"front": 0, "back": 0}
		var stray: PackedStringArray = []
		var kept: PackedStringArray = []
		for tick in 440:
			fixture.release(0)
			if tick >= 40 and tick < 90:
				fixture.intents[0].move_x = 1
			elif tick >= 90 and tick < 140:
				fixture.intents[0].move_x = -1
			var command: int = _script_command(tick)
			if command != 0:
				fixture.press(0, command)
			fixture.step()
			var fighter: FighterState = fixture.fighter(0)
			solver.advance(Ticks.DELTA)
			solver.solve(fighter, fixture.fighter(1), pose)
			rig.apply(pose, 1, Ticks.DELTA)
			for side in ["front", "back"]:
				var branch: int = _elbow_branch(rig, side)
				if branch == 0:
					continue
				if last[side] != 0 and branch != last[side] and not _windup_flip(fighter):
					stray.append("%s tick %d state %d phase %d" % [side, tick, fighter.state, fighter.move_phase])
				last[side] = branch
				if fighter.state == FighterState.State.IDLE and fighter.state_ticks > SETTLED_GUARD_TICKS and branch != _free_branch(rig, side, data, pose):
					kept.append("%s tick %d" % [side, tick])
		assert_true(stray.is_empty(), "%s elbow changed side outside a windup: %s" % [id, ", ".join(stray)])
		assert_true(kept.is_empty(), "%s settled guard keeps an elbow side the pose does not ask for: %s" % [id, ", ".join(kept)])
		rig.free()
