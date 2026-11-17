extends TestCase

const CHARACTERS_ROOT: String = "res://data/characters"
const SAMPLES: int = 24
const TOLERANCE: float = 12.0
const UNSYNCED_STYLES: Array[MoveData.TechniqueStyle] = [MoveData.TechniqueStyle.THROW]


func _characters() -> Array[CharacterData]:
	var found: Array[CharacterData] = []
	for folder in DirAccess.get_directories_at(CHARACTERS_ROOT):
		var path: String = "%s/%s/%s.tres" % [CHARACTERS_ROOT, folder, folder]
		if ResourceLoader.exists(path):
			var data: CharacterData = CharacterResolver.resolve(load(path) as CharacterData)
			if data.art != null:
				found.append(data)
	return found


func _blade_moves(data: CharacterData) -> Array[MoveData]:
	var moves: Array[MoveData] = []
	moves.append_array(data.light_chain)
	for move in [data.heavy, data.forward_heavy, data.counter, data.aerial_light, data.aerial_heavy]:
		if move != null:
			moves.append(move)
	if data.heavy.chained(ChainRoute.Trigger.HEAVY) != null:
		moves.append(data.heavy.chained(ChainRoute.Trigger.HEAVY))
	moves.append(BladeLockConfig.DISENGAGE_MOVE)
	if data.ability != null and data.ability.move != null and data.ability.kind != AbilityData.Kind.STANCE:
		moves.append(data.ability.move)
	for technique in [data.technique_forward, data.technique_back, data.technique_air]:
		if technique != null and not technique.technique_style in UNSYNCED_STYLES and not moves.has(technique):
			moves.append(technique)
	return moves


func _blade_crosses_hitbox(data: CharacterData, move: MoveData) -> bool:
	var config: CombatConfig = DuelFixture.CONFIG
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, data, config)
	fighter.state = FighterState.State.HEAVY_ATTACK if move.is_heavy() else FighterState.State.ATTACKING
	fighter.move = move
	fighter.move_phase = FighterState.Phase.ACTIVE
	fighter.chain_index = maxi(data.light_chain.find(move), 0)
	fighter.on_ground = not move.is_aerial()
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	var pose: RigPose = RigPose.new()
	var geometry: WeaponPose = WeaponPose.new()
	var hitbox: Rect2 = CombatGeometry.hitbox(config, fighter, move).grow(TOLERANCE)
	var scale: float = data.art.dim("scale")
	for tick in move.active_ticks():
		fighter.phase_ticks = tick
		solver.solve(fighter, fighter, pose)
		geometry.compute(data.weapon, pose)
		if _segment_in(geometry.blade_base, geometry.tip(), scale, hitbox):
			return true
		if data.weapon.kind == WeaponData.Kind.DUAL and _segment_in(geometry.second_base, geometry.second_base + geometry.second_direction * geometry.second_length, scale, hitbox):
			return true
	return false


func _segment_in(base: Vector2, tip: Vector2, scale: float, hitbox: Rect2) -> bool:
	for sample in SAMPLES + 1:
		var point: Vector2 = base.lerp(tip, float(sample) / SAMPLES) * scale
		if hitbox.has_point(Vector2(point.x, -point.y)):
			return true
	return false


func test_every_blade_crosses_its_hitbox_during_active() -> void:
	var characters: Array[CharacterData] = _characters()
	assert_gt(characters.size(), 1.0)
	for data in characters:
		for move in _blade_moves(data):
			assert_true(_blade_crosses_hitbox(data, move), "%s %s" % [data.id, move.id])


func test_trail_only_during_active() -> void:
	var data: CharacterData = DuelFixture.GUARDIAN
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, data, DuelFixture.CONFIG)
	fighter.state = FighterState.State.ATTACKING
	fighter.move = data.light_chain[0]
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	var pose: RigPose = RigPose.new()
	fighter.move_phase = FighterState.Phase.STARTUP
	solver.solve(fighter, fighter, pose)
	assert_false(pose.trail)
	fighter.move_phase = FighterState.Phase.ACTIVE
	solver.solve(fighter, fighter, pose)
	assert_true(pose.trail)


func test_visual_progress_ends_with_the_recovery_cut_on_contact() -> void:
	for path in ["res://data/techniques/dash_slash.tres", "res://data/techniques/plunge.tres"]:
		var move: MoveData = load(path)
		assert_gt(move.recovery_on_hit, 0.0, path)
		var fighter: FighterState = FighterState.new()
		fighter.setup(0, DuelFixture.GUARDIAN, DuelFixture.CONFIG)
		fighter.move = move
		fighter.move_phase = FighterState.Phase.RECOVERY
		fighter.recovery_cut = Ticks.from_seconds(move.recovery_on_hit)
		fighter.phase_ticks = fighter.recovery_cut
		assert_almost(PoseSolver.move_progress(fighter, move), 1.0, 0.0001, "%s ends its recovery on the last tick of the attack" % path)
		fighter.recovery_cut = -1
		assert_lt(PoseSolver.move_progress(fighter, move), 1.0, "%s without contact keeps the whole recovery" % path)


func test_visual_progress_counts_the_sidearm_draw() -> void:
	var hero: CharacterData = StoryCampaign.create("Iria", 0, 3, 0, 0, 1).protagonist()
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, hero, DuelFixture.CONFIG)
	fighter.move = load("res://data/techniques/double_draw.tres")
	assert_true(fighter.draws_sidearm())
	fighter.move_phase = FighterState.Phase.STARTUP
	fighter.phase_ticks = fighter.move.startup_ticks()
	assert_lt(PoseSolver.move_progress(fighter, fighter.move), 1.0, "the draw is still under way")
	fighter.phase_ticks = fighter.move_startup_ticks()
	assert_almost(PoseSolver.move_progress(fighter, fighter.move), 1.0, 0.0001)
	fighter.move_phase = FighterState.Phase.RECOVERY
	fighter.phase_ticks = fighter.move_recovery_ticks()
	assert_almost(PoseSolver.move_progress(fighter, fighter.move), 1.0, 0.0001)
