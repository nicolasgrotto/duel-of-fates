extends TestCase

const FAMILIES_ROOT: String = "res://data/families"


func _character(id: StringName, with_profile: bool) -> CharacterData:
	var data: CharacterData = CharacterRoster.character(id).duplicate()
	data.family = data.family.duplicate()
	if not with_profile:
		data.family.reactions = null
	return data


func _hit_pose(data: CharacterData, heavy: bool, move: MoveData, behind: bool, tick: int) -> RigPose:
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, data, DuelFixture.CONFIG)
	fighter.state = FighterState.State.HIT
	fighter.state_ticks = tick
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	solver.reactions.take_hit(heavy, move, behind)
	var pose: RigPose = RigPose.new()
	solver.solve(fighter, fighter, pose)
	return pose


func _signature(pose: RigPose) -> Array:
	return [pose.torso_angle, pose.head_angle, pose.pelvis, pose.grip, pose.off_hand, pose.front_foot, pose.back_foot, pose.blade_angle]


func _descending(data: CharacterData) -> MoveData:
	var move: MoveData = data.light_chain[0].duplicate()
	move.cut = MoveData.Cut.DESCENDING
	return move


func test_every_family_names_a_reaction_profile() -> void:
	for file in DirAccess.get_files_at(FAMILIES_ROOT):
		if file.ends_with(".tres"):
			var family: MotionFamily = load(FAMILIES_ROOT.path_join(file))
			assert_true(family.reactions != null, file)


func test_without_a_profile_the_hit_ignores_force_line_and_side() -> void:
	for id in [&"wasp", &"guardian", &"shadow", &"bastion", &"heron", &"forge"]:
		var data: CharacterData = _character(id, false)
		for tick in [0, 3, 9]:
			var plain: Array = _signature(_hit_pose(data, false, null, false, tick))
			var loaded: Array = _signature(_hit_pose(data, true, _descending(data), true, tick))
			assert_eq(loaded, plain, "%s tick %d" % [id, tick])


func test_heavy_hits_throw_the_body_further_than_light_ones() -> void:
	for id in [&"wasp", &"guardian", &"shadow", &"bastion", &"heron", &"forge"]:
		var data: CharacterData = _character(id, true)
		var light: RigPose = _hit_pose(data, false, null, false, 4)
		var heavy: RigPose = _hit_pose(data, true, null, false, 4)
		assert_lt(heavy.torso_angle, light.torso_angle, "%s leans back further on a heavy hit" % id)
		assert_lt(heavy.back_foot.x, light.back_foot.x, "%s steps back further on a heavy hit" % id)


func test_a_hit_from_behind_bends_the_body_forward() -> void:
	var data: CharacterData = _character(&"guardian", true)
	assert_lt(_hit_pose(data, false, null, false, 2).torso_angle, 0.0)
	assert_gt(_hit_pose(data, false, null, true, 2).torso_angle, 0.0)


func test_a_descending_cut_drops_the_body_lower() -> void:
	var data: CharacterData = _character(&"guardian", true)
	var level: RigPose = _hit_pose(data, false, null, false, 2)
	var descending: RigPose = _hit_pose(data, false, _descending(data), false, 2)
	assert_gt(descending.pelvis.y, level.pelvis.y)
