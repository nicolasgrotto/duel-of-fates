extends TestCase

const DEFAULT_SET: ReactionSet = preload("res://data/reactions/sets/default.tres")
const FAMILIES_ROOT: String = "res://data/families"
const CHARACTERS_ROOT: String = "res://data/characters"
const IDENTITIES: Array[StringName] = [&"awakened_shadow", &"elder", &"heron"]
const STANDARD_FAMILIES: Array[StringName] = [&"guardian", &"versatile"]


func _player(id: StringName) -> ReactionPlayer:
	var data: CharacterData = CharacterRoster.character(id)
	var player: ReactionPlayer = ReactionPlayer.new()
	player.setup(data.family, ReactionIdentity.for_character(id))
	return player


func _expected(id: StringName, category: StringName) -> ReactionClip:
	var identity: ReactionIdentity = ReactionIdentity.for_character(id)
	if identity != null and identity.clips.has(category):
		return identity.clips[category]
	var family_set: ReactionSet = CharacterRoster.character(id).family.reactions
	return family_set.clips.get(category, DEFAULT_SET.clips[category])


func test_every_character_resolves_every_category_character_then_family_then_default() -> void:
	for id in CharacterRoster.IDS + CharacterRoster.VARIANTS:
		var player: ReactionPlayer = _player(id)
		for category in DEFAULT_SET.clips:
			assert_eq(player.clip_for(category), _expected(id, category), "%s %s" % [id, category])


func test_character_without_identity_file_uses_its_family() -> void:
	var player: ReactionPlayer = _player(&"bastion")
	assert_eq(player.identity, null)
	assert_eq(player.reactions, CharacterRoster.character(&"bastion").family.reactions)
	assert_eq(player.origin(&"shock"), &"family")
	assert_eq(player.origin(&"blade"), &"default")
	assert_eq(player.give, 1.0)
	assert_eq(player.recovery, 1.0)


func test_identity_files_exist_only_for_the_approved_identities() -> void:
	var found: Array[StringName] = []
	for folder in DirAccess.get_directories_at(CHARACTERS_ROOT):
		if ResourceLoader.exists(ReactionIdentity.PATH % [folder, folder]):
			found.append(StringName(folder))
	found.sort()
	assert_eq(found, IDENTITIES)


func test_identities_change_how_the_body_gives_not_the_family_set() -> void:
	var shadow: ReactionPlayer = _player(&"awakened_shadow")
	assert_eq(shadow.reactions, _player(&"shadow").reactions)
	assert_lt(shadow.give, 1.0)
	assert_lt(shadow.tremor_amplitude, 1.0)
	assert_gt(_player(&"elder").recovery, 1.0)
	assert_gt(_player(&"heron").turn_gain, 1.0)


func test_family_sets_only_name_known_categories() -> void:
	for file in DirAccess.get_files_at(FAMILIES_ROOT):
		if not file.ends_with(".tres"):
			continue
		var family: MotionFamily = load(FAMILIES_ROOT.path_join(file))
		for category in family.reactions.clips:
			assert_true(DEFAULT_SET.clips.has(category), "%s %s" % [family.id, category])
		if STANDARD_FAMILIES.has(family.id):
			assert_eq(family.reactions.clips.size(), 0, "%s keeps the default body" % family.id)
		else:
			assert_gt(family.reactions.clips.size(), 0.0, "%s has its own body" % family.id)


func test_half_give_halves_the_hit_jolt() -> void:
	var data: CharacterData = CharacterRoster.character(&"shadow")
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, data, DuelFixture.CONFIG)
	fighter.state = FighterState.State.HIT
	fighter.state_ticks = 2
	var crouches: Array[float] = []
	for identity in [null, ReactionIdentity.for_character(&"awakened_shadow")]:
		var player: ReactionPlayer = ReactionPlayer.new()
		player.setup(data.family, identity)
		player.take_hit(true, data.heavy, false)
		var pose: RigPose = RigPose.new()
		crouches.append(player.jolt(fighter, pose, 0.0, Vector2.ZERO).x)
	assert_gt(crouches[0], 0.0)
	assert_almost(crouches[1], crouches[0] * 0.5, 0.0001)
