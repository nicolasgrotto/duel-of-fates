extends TestCase

const BASE_ART: String = "res://assets/characters/guardian/art.tres"
const EFFECTS: EffectsConfig = preload("res://data/balance/effects_config.tres")
const SCALED_CAST: Array[StringName] = [&"wasp", &"heron", &"lynx", &"forge", &"awakened_shadow", &"bastion"]
const HERON_STYLE: int = 2
const GUARD_SETTLE_TICKS: int = 4
const KNOWN_INVERTED_TORSO_KEY: PackedStringArray = ["lynx/attack_1"]
const BODY_PARTS: PackedStringArray = ["torso", "head", "hair", "thigh", "shin", "boot", "skirt"]


func _texture() -> ImageTexture:
	var image: Image = Image.create(4, 4, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.5, 1.0 / 7.0, 0.0, 1.0))
	return ImageTexture.create_from_image(image)


func _frame(id: StringName, key: PackedFloat32Array) -> BodyFrame:
	var frame: BodyFrame = BodyFrame.new()
	frame.id = id
	frame.texture = _texture()
	frame.normal = _texture()
	frame.pivot = Vector2(2.0, 3.0)
	frame.key = key
	return frame


func _painted_body() -> BodyFrameSet:
	var frames: BodyFrameSet = BodyFrameSet.new()
	frames.painted_parts = BODY_PARTS.duplicate()
	return frames


func _frames_with(keys: Array) -> BodyFrameSet:
	var frames: BodyFrameSet = _painted_body()
	for index in keys.size():
		frames.frames.append(_frame(StringName("f%d" % index), keys[index]))
	return frames


func test_nearest_frame_follows_the_pose_with_hysteresis_and_a_limit() -> void:
	var frames: BodyFrameSet = _frames_with([PackedFloat32Array([0, 0, 0, 0, 0, 0]), PackedFloat32Array([0.4, 0, 0.4, 0, 0, 0])])
	assert_eq(frames.nearest(PackedFloat32Array([0.05, 0, 0, 0, 0, 0])), 0)
	assert_eq(frames.nearest(PackedFloat32Array([0.38, 0, 0.38, 0, 0, 0])), 1)
	var middle: PackedFloat32Array = PackedFloat32Array([0.21, 0, 0.21, 0, 0, 0])
	assert_eq(frames.nearest(middle, 0), 0, "keeps the current frame near the middle")
	assert_eq(frames.nearest(PackedFloat32Array([PI, 0, PI, 0, 0, 0])), -1, "too far from every frame")
	assert_almost(BodyFrameSet.distance(PackedFloat32Array([PI - 0.1]), PackedFloat32Array([-PI + 0.1])), 0.2 * BodyFrameSet.KEY_WEIGHTS[0])


func _rig_with(frames: BodyFrameSet) -> FighterRig:
	var data: CharacterData = (load(CharacterRoster.path(&"guardian")) as CharacterData).duplicate()
	var art: FighterArt = (load(BASE_ART) as FighterArt).duplicate()
	art.body_frames = frames
	data.art = art
	var rig: FighterRig = FighterRig.new()
	rig.build(data, data.costumes[0])
	return rig


func test_drawn_body_replaces_the_body_parts_and_keeps_the_arms() -> void:
	var probe: FighterRig = _rig_with(null)
	var pose: RigPose = RigPose.new()
	probe.apply(pose, 1, 1.0 / 60.0)
	var key: PackedFloat32Array = BodyFrameSet.key_from(probe._bones)
	var drop: float = _drop(probe._bones, 1.0 / probe.art.pixels_per_unit)
	probe.free()
	var frames: BodyFrameSet = _frames_with([key])
	frames.frames[0].foot_drop = drop
	var rig: FighterRig = _rig_with(frames)
	rig.apply(pose, 1, 1.0 / 60.0)
	assert_true(rig.drawn_body_shown())
	assert_false((rig._sprites["torso:torso"] as Sprite2D).visible, "the drawn body hides the torso part")
	assert_false((rig._sprites["thigh_front:thigh"] as Sprite2D).visible)
	assert_true((rig._sprites["upper_arm_front:upper_arm"] as Sprite2D).visible, "arms stay on the rig")
	assert_true((rig._sprites["hand_front:hand"] as Sprite2D).visible)
	assert_eq(rig._drawn.position, (rig._bones["pelvis"] as Bone2D).position)
	assert_eq(rig._drawn.offset, -Vector2(2.0, 3.0))
	assert_eq(rig._drawn.material, rig.shader_material, "the costume palette still applies")
	rig.free()


func _shown_rig() -> FighterRig:
	var probe: FighterRig = _rig_with(null)
	var pose: RigPose = RigPose.new()
	probe.apply(pose, 1, 1.0 / 60.0)
	var key: PackedFloat32Array = BodyFrameSet.key_from(probe._bones)
	var drop: float = _drop(probe._bones, 1.0 / probe.art.pixels_per_unit)
	probe.free()
	var frames: BodyFrameSet = _frames_with([key])
	frames.frames[0].foot_drop = drop
	var rig: FighterRig = _rig_with(frames)
	rig.apply(pose, 1, 1.0 / 60.0)
	return rig


func test_painted_parts_follow_the_written_list() -> void:
	assert_true(BodyFrameSet.new().painted_parts.is_empty(), "nothing is painted until the pipeline writes it")
	var plain: BodyFrameSet = _painted_body()
	plain.painted_parts.append("hood")
	for part in ["torso", "head", "hair", "thigh", "shin", "boot", "skirt", "hood"]:
		assert_true(plain.is_painted(part), part)
	assert_false(plain.is_painted("upper_arm"))
	var written: BodyFrameSet = BodyFrameSet.new()
	written.painted_parts = PackedStringArray(["torso", "mask"])
	assert_true(written.is_painted("mask"))
	assert_false(written.is_painted("head"), "only the written parts count")
	assert_true(written.fits(PackedStringArray(["mask"])))
	assert_false(written.fits(PackedStringArray(["hair"])), "the costume hides the painted mask")
	assert_true(plain.fits(PackedStringArray(["hood"])), "only the painted head covers decide the fit")


func test_every_drawn_frame_set_writes_its_painted_parts() -> void:
	for id in CharacterRoster.IDS + CharacterRoster.VARIANTS:
		var frames: BodyFrameSet = (load(CharacterRoster.path(id)) as CharacterData).art.body_frames
		if frames == null:
			continue
		assert_false(frames.painted_parts.is_empty(), String(id))
		for part in ["torso", "head", "hair", "thigh", "shin", "boot", "skirt"]:
			assert_true(frames.painted_parts.has(part), "%s paints %s" % [id, part])


func test_declared_static_parts_are_shown_by_the_default_costume() -> void:
	var declared: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/art/pipeline/painted_parts.json"))
	assert_false(declared.is_empty())
	for id in declared:
		var data: CharacterData = load(CharacterRoster.path(StringName(id))) as CharacterData
		var base: FighterArt = data.art.identity()
		for part in declared[id]:
			assert_true(base.default_parts.has(part), "%s shows %s by default" % [id, part])
			assert_true(data.art.body_frames.painted_parts.has(part), "%s paints %s" % [id, part])


func test_the_visibility_rule_is_recalculated_on_every_path() -> void:
	var rig: FighterRig = _shown_rig()
	var torso: Sprite2D = rig._sprites["torso:torso"]
	var shin: Sprite2D = rig._sprites["shin_front:shin"]
	var arm: Sprite2D = rig._sprites["upper_arm_front:upper_arm"]
	assert_true(rig.drawn_body_shown())
	assert_false(torso.visible, "painted while the frame shows")
	assert_true(arm.visible, "never painted")
	rig.wear_intro_cloak()
	assert_false(torso.visible, "the intro cloak keeps the rule")
	rig.remove_intro_cloak()
	assert_false(torso.visible)
	rig.sever(MoveData.Limb.LEG, true)
	assert_false(shin.visible, "severed")
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	assert_false(rig.drawn_body_shown(), "a cut drops the frame")
	assert_true(torso.visible, "the rig body returns with the mannequin")
	assert_false(shin.visible, "the severed shin stays hidden")
	rig.restore()
	assert_true(shin.visible)
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	assert_true(rig.drawn_body_shown())
	assert_false(torso.visible, "the frame hides the painted torso again")
	assert_false(shin.visible, "the restored shin is painted too")
	rig.free()


func _caped_rig(painted_cloth: Dictionary) -> FighterRig:
	var probe: FighterRig = _rig_with(null)
	var pose: RigPose = RigPose.new()
	probe.apply(pose, 1, 1.0 / 60.0)
	var key: PackedFloat32Array = BodyFrameSet.key_from(probe._bones)
	var drop: float = _drop(probe._bones, 1.0 / probe.art.pixels_per_unit)
	probe.free()
	var frames: BodyFrameSet = _frames_with([key])
	frames.frames[0].foot_drop = drop
	frames.painted_cloth = painted_cloth
	var data: CharacterData = (load(CharacterRoster.path(&"guardian")) as CharacterData).duplicate()
	var art: FighterArt = (load(BASE_ART) as FighterArt).duplicate()
	art.body_frames = frames
	data.art = art
	var costume: CostumeData = data.costumes[0].duplicate()
	costume.show_parts = PackedStringArray(["cape"])
	var rig: FighterRig = FighterRig.new()
	rig.build(data, costume)
	rig.apply(pose, 1, 1.0 / 60.0)
	return rig


func _cape(rig: FighterRig) -> ClothStrip:
	for cloth in rig._cloths:
		if rig._cloth_part(cloth) == "cape":
			return cloth
	return null


func test_a_painted_cloth_draws_only_below_its_painted_share() -> void:
	var rig: FighterRig = _caped_rig({"cape": 0.4})
	var cape: ClothStrip = _cape(rig)
	assert_true(cape != null)
	assert_true(rig.drawn_body_shown())
	assert_true(cape.visible, "the cape is not hidden as a whole")
	assert_almost(cape.painted_fraction, 0.4)
	rig.sever(MoveData.Limb.LEG, true)
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	assert_false(rig.drawn_body_shown())
	assert_eq(cape.painted_fraction, 0.0, "the mannequin shows the whole cape")
	rig.free()


func test_without_a_declaration_the_cloth_draws_whole() -> void:
	var rig: FighterRig = _caped_rig({})
	var cape: ClothStrip = _cape(rig)
	assert_true(rig.drawn_body_shown())
	assert_eq(cape.painted_fraction, 0.0)
	assert_true(rig._cloth_painted.is_empty())
	rig.free()


func test_cloth_strip_starts_below_the_painted_share() -> void:
	var strip: ClothStrip = ClothStrip.new()
	strip.configure({"length": 40.0, "segments": 4}, null)
	strip.simulate(Vector2.ZERO, 0.0, 1, 1.0 / 60.0)
	assert_eq(strip._visible_start(1, 0.25), strip._points[1], "a segment boundary keeps its point")
	assert_eq(strip._visible_start(1, 0.1), strip._points[1], "a share above the segment keeps its start")
	var middle: Vector2 = strip._visible_start(1, 0.375)
	assert_true(middle.is_equal_approx(strip._points[1].lerp(strip._points[2], 0.5)), "half of the second segment")
	strip.free()


func test_part_shown_is_the_single_rule() -> void:
	var item: Node2D = Node2D.new()
	assert_true(FighterRig.part_shown(item, true, false))
	assert_false(FighterRig.part_shown(item, true, true))
	assert_true(FighterRig.part_shown(item, false, true))
	item.set_meta(FighterRig.SEVERED, true)
	assert_false(FighterRig.part_shown(item, false, false))
	item.free()


func test_severed_leg_falls_back_to_the_rig_body() -> void:
	var probe: FighterRig = _rig_with(null)
	var pose: RigPose = RigPose.new()
	probe.apply(pose, 1, 1.0 / 60.0)
	var key: PackedFloat32Array = BodyFrameSet.key_from(probe._bones)
	probe.free()
	var rig: FighterRig = _rig_with(_frames_with([key]))
	rig.apply(pose, 1, 1.0 / 60.0)
	rig.sever(MoveData.Limb.LEG, true)
	rig.apply(pose, 1, 1.0 / 60.0)
	assert_false(rig.drawn_body_shown())
	assert_true((rig._sprites["torso:torso"] as Sprite2D).visible)
	assert_false((rig._sprites["shin_front:shin"] as Sprite2D).visible, "the cut part stays hidden")
	rig.restore()
	rig.apply(pose, 1, 1.0 / 60.0)
	assert_true(rig.drawn_body_shown())
	rig.free()


func test_toggle_turns_the_drawn_body_off() -> void:
	var probe: FighterRig = _rig_with(null)
	probe.apply(RigPose.new(), 1, 1.0 / 60.0)
	var key: PackedFloat32Array = BodyFrameSet.key_from(probe._bones)
	probe.free()
	var data: CharacterData = (load(CharacterRoster.path(&"guardian")) as CharacterData).duplicate()
	var art: FighterArt = (load(BASE_ART) as FighterArt).duplicate()
	art.body_frames = _frames_with([key])
	art.drawn_body = false
	data.art = art
	var rig: FighterRig = FighterRig.new()
	rig.build(data, data.costumes[0])
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	assert_false(rig.drawn_body_shown())
	assert_true(rig._drawn == null)
	rig.free()


func _drop(bones: Dictionary, texel: float) -> float:
	var ankle: float = maxf((bones["boot_front"] as Node2D).position.y, (bones["boot_back"] as Node2D).position.y)
	return (ankle - (bones["pelvis"] as Node2D).position.y) / texel


func _bones(rotations: Array, ankle: float) -> Dictionary:
	var bones: Dictionary = {}
	for index in BodyFrameSet.KEY_BONES.size():
		var bone: Bone2D = Bone2D.new()
		bone.rotation = rotations[index]
		bones[BodyFrameSet.KEY_BONES[index]] = bone
	for name in ["pelvis", "boot_front", "boot_back"]:
		bones[name] = Bone2D.new()
	(bones["boot_front"] as Bone2D).position.y = ankle
	(bones["boot_back"] as Bone2D).position.y = ankle
	return bones


func _free(bones: Dictionary) -> void:
	for bone in bones.values():
		bone.free()


func test_a_new_frame_waits_the_minimum_hold() -> void:
	var a: PackedFloat32Array = PackedFloat32Array([0, 0, 0, 0, 0, 0])
	var b: PackedFloat32Array = PackedFloat32Array([0.4, 0, 0.4, 0, 0, 0])
	var drawn: DrawnBody = DrawnBody.new()
	drawn.setup(_frames_with([a, b]), 1.0, null, [])
	var near_a: Dictionary = _bones(Array(a), 0.0)
	var near_b: Dictionary = _bones(Array(b), 0.0)
	drawn.update_pose(near_a, 0.0)
	assert_eq(drawn.current, 0)
	drawn.update_pose(near_b, 0.02)
	assert_eq(drawn.current, 0, "a frame just shown is held")
	drawn.update_pose(near_b, drawn.frame_set.min_hold_seconds)
	assert_eq(drawn.current, 1, "the old frame was held long enough")
	drawn.update_pose(near_a, 0.02)
	assert_eq(drawn.current, 1, "a frame shown for less than the minimum stays")
	drawn.update_pose(near_a, drawn.frame_set.min_hold_seconds)
	assert_eq(drawn.current, 0)
	_free(near_a)
	_free(near_b)
	drawn.free()


func test_the_frame_follows_the_live_feet_within_a_limit() -> void:
	var key: PackedFloat32Array = PackedFloat32Array([0, 0, 0, 0, 0, 0])
	var frames: BodyFrameSet = _frames_with([key])
	frames.frames[0].foot_drop = 10.0
	var drawn: DrawnBody = DrawnBody.new()
	drawn.setup(frames, 1.5, null, [])
	var close: Dictionary = _bones(Array(key), 11.0 * 1.5)
	drawn.update_pose(close, 1.0)
	assert_almost(drawn.position.y, 1.5, 0.001, "one pixel lower, like the live feet")
	var far: Dictionary = _bones(Array(key), 20.0 * 1.5)
	drawn.update_pose(far, 1.0)
	assert_almost(drawn.position.y, frames.foot_follow_limit * 1.5, 0.001, "never more than the limit")
	_free(close)
	_free(far)
	drawn.free()


func test_costume_without_a_baked_head_cover_keeps_the_rig() -> void:
	var frames: BodyFrameSet = _frames_with([PackedFloat32Array([0, 0, 0, 0, 0, 0])])
	frames.painted_parts.append("hood")
	assert_true(frames.fits(PackedStringArray(["hood", "hair"])))
	assert_false(frames.fits(PackedStringArray(["hair"])), "the costume hides the hood painted on the body")
	var data: CharacterData = (load(CharacterRoster.path(&"shadow")) as CharacterData).duplicate()
	var art: FighterArt = (load("res://assets/characters/shadow/art.tres") as FighterArt).duplicate()
	art.body_frames = frames
	data.art = art
	var hooded: FighterRig = FighterRig.new()
	hooded.build(data, data.costumes[0])
	assert_true(hooded._drawn != null, "the hooded costume uses the drawn body")
	hooded.free()
	var bare: FighterRig = FighterRig.new()
	bare.build(data, data.costumes[1])
	assert_true(bare._drawn == null, "the costume without hood falls back to the rig")
	bare.free()


func test_frames_of_the_state_category_win_over_a_closer_frame() -> void:
	var frames: BodyFrameSet = BodyFrameSet.new()
	frames.frames.append(_frame(&"guard", PackedFloat32Array([0, 0, 0, 0, 0, 0])))
	frames.frames.append(_frame(&"walk_3", PackedFloat32Array([0.3, 0, 0, 0, 0, 0])))
	var key: PackedFloat32Array = PackedFloat32Array([0.25, 0, 0, 0, 0, 0])
	assert_eq(frames.nearest(key), 1, "without a category the closest frame wins")
	assert_eq(frames.nearest(key, -1, &"guard"), 0, "standing keeps the guard frame")
	assert_eq(frames.nearest(key, 0, &"walk"), 1, "walking leaves the guard frame")
	assert_eq(frames.nearest(key, -1, &"dodge"), -1, "a category without frames uses the mannequin")
	assert_eq(frames.nearest(key, 1, BodyFrameSet.MANNEQUIN), -1, "a state without frames uses the mannequin")


func test_every_state_has_a_category_or_the_mannequin() -> void:
	var fighter: FighterState = FighterState.new()
	var expected: Dictionary = {
		FighterState.State.IDLE: &"guard", FighterState.State.WALKING: &"walk", FighterState.State.ATTACKING: &"attack",
		FighterState.State.HEAVY_ATTACK: &"attack", FighterState.State.BLADE_LOCK: &"attack", FighterState.State.BLOCKING: &"defense",
		FighterState.State.HIT: &"hit", FighterState.State.STAGGERED: &"hit", FighterState.State.STUNNED: &"hit", FighterState.State.DODGING: &"dodge",
		FighterState.State.JUMPING: BodyFrameSet.AIRBORNE, FighterState.State.CASTING: &"guard", FighterState.State.CHANNELING: &"guard",
	}
	for state: int in FighterState.State.values():
		fighter.state = state
		assert_eq(BodyFrameSet.category_for(fighter), expected.get(state, BodyFrameSet.MANNEQUIN), "state %s" % FighterState.State.keys()[state])


func test_the_jump_takes_dodge_and_attack_frames_but_never_guard() -> void:
	var frames: BodyFrameSet = _frames_with([PackedFloat32Array([0, 0, 0, 0, 0, 0])])
	frames.frames[0].id = &"guard"
	frames.frames.append(_frame(&"dodge_1", PackedFloat32Array([0, 0, 0, 2.0, 0, 0])))
	frames.frames.append(_frame(&"attack_1", PackedFloat32Array([0.4, 0, 0, 0, 0, 0])))
	var standing: PackedFloat32Array = PackedFloat32Array([0.05, 0, 0, 0, 0, 0])
	assert_eq(frames.nearest(standing, -1, BodyFrameSet.AIRBORNE), 2, "rising and falling use the closest attack frame, not the guard")
	var tucked: PackedFloat32Array = PackedFloat32Array([0, 0, 0, 1.9, 0, 0])
	assert_eq(frames.nearest(tucked, 2, BodyFrameSet.AIRBORNE), 1, "the apex uses the dodge frame")
	assert_true(frames.accepts(1, tucked, BodyFrameSet.AIRBORNE))
	assert_false(frames.accepts(0, standing, BodyFrameSet.AIRBORNE), "a guard frame never shows in the air")


func test_each_category_has_its_own_distance_limit() -> void:
	var frames: BodyFrameSet = _frames_with([PackedFloat32Array([0, 0, 0, 0, 0, 0])])
	frames.frames[0].id = &"walk_1"
	frames.frames.append(_frame(&"attack_1", PackedFloat32Array([0, 0, 0, 0, 0, 0])))
	var key: PackedFloat32Array = PackedFloat32Array([0.6, 0, 0, 0, 0, 0])
	var gap: float = BodyFrameSet.distance(key, frames.frames[0].key)
	assert_lt(frames.limit_for(&"walk"), gap)
	assert_lt(gap, frames.limit_for(&"attack"))
	assert_eq(frames.nearest(key, -1, &"walk"), -1, "walking past its limit uses the mannequin")
	assert_eq(frames.nearest(key, -1, &"attack"), 1, "attacks keep a wider limit")
	assert_eq(frames.nearest(key, 0, &"walk"), -1, "the current frame is not kept past the limit")


func test_the_minimum_hold_never_keeps_a_frame_of_another_category() -> void:
	var frames: BodyFrameSet = BodyFrameSet.new()
	frames.frames.append(_frame(&"guard", PackedFloat32Array([0, 0, 0, 0, 0, 0])))
	frames.frames.append(_frame(&"walk_1", PackedFloat32Array([0.1, 0, 0, 0, 0, 0])))
	var drawn: DrawnBody = DrawnBody.new()
	drawn.setup(frames, 1.0, null, [])
	var bones: Dictionary = _bones([0.05, 0, 0, 0, 0, 0], 0.0)
	drawn.update_pose(bones, 0.0, &"guard")
	assert_eq(drawn.current, 0)
	drawn.update_pose(bones, 0.0, &"walk")
	assert_eq(drawn.current, 1, "walking switches at once, even inside the minimum hold")
	drawn.update_pose(bones, 0.0, BodyFrameSet.MANNEQUIN)
	assert_eq(drawn.current, -1, "a jump drops the frame at once")
	assert_false(drawn.visible)
	_free(bones)
	drawn.free()


func test_protagonist_keeps_the_rig_head_over_a_body_cut_at_the_neck() -> void:
	var campaign: StoryCampaign = StoryCampaign.create("Teste", 0, 1, 0, 0, 1)
	campaign.hair = 4
	campaign.beard = 2
	var data: CharacterData = campaign.protagonist()
	assert_false(data.art.drawn_head)
	var rig: FighterRig = FighterRig.new()
	rig.build(data, campaign.appearance())
	assert_true(rig._drawn != null, "the style body is drawn even when the outfit has no hood")
	assert_true(rig._drawn.neck_cut)
	assert_false(rig._drawn._parts.has(rig._sprites["head:head"]), "the rig head is never hidden by the drawn body")
	assert_false(rig._drawn._parts.has(rig._sprites["head:hair_long"]), "the chosen hair comes from the rig")
	assert_true(rig._drawn._parts.has(rig._sprites["torso:torso"]), "the torso comes from the drawn body")
	rig._drawn._cut_at_neck(rig._bones)
	assert_eq((rig._drawn.material as ShaderMaterial).get_shader_parameter(&"clip2_enabled"), true, "the drawn body is cut at the neck")
	assert_eq(rig.shader_material.get_shader_parameter(&"clip2_enabled"), null, "the rig parts are not cut")
	assert_ne(rig._drawn.material, rig.shader_material)
	assert_eq((rig._drawn.material as ShaderMaterial).get_shader_parameter(&"palette"), rig.shader_material.get_shader_parameter(&"palette"), "the drawn body keeps the outfit colors")
	rig.free()
	var fighter: CharacterData = load(CharacterRoster.path(&"shadow")) as CharacterData
	assert_true(fighter.art.drawn_head, "the roster fighter keeps its painted head")


func test_the_frame_texel_ignores_the_character_scale() -> void:
	var drawn: DrawnBody = DrawnBody.new()
	drawn.setup(_frames_with([PackedFloat32Array([0, 0, 0, 0, 0, 0])]), 1.5, null, [], 1.06)
	assert_almost(drawn.scale.x * 1.06, 1.5, 0.0001, "the rig scale is undone")
	assert_almost(drawn.scale.y, drawn.scale.x, 0.0001)
	drawn.free()


func test_scaled_feet_are_measured_in_frame_texels() -> void:
	var key: PackedFloat32Array = PackedFloat32Array([0, 0, 0, 0, 0, 0])
	var frames: BodyFrameSet = _frames_with([key])
	frames.frames[0].foot_drop = 10.0
	var drawn: DrawnBody = DrawnBody.new()
	drawn.setup(frames, 1.5, null, [], 1.06)
	var close: Dictionary = _bones(Array(key), 11.0 * drawn.frame_texel())
	drawn.update_pose(close, 1.0)
	assert_almost(drawn.position.y * 1.06, 1.5, 0.001, "one grid pixel lower once the rig scale applies")
	_free(close)
	drawn.free()


func _guard_rig(data: CharacterData, costume: CostumeData) -> FighterRig:
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, data, DuelFixture.CONFIG)
	var rival: FighterState = FighterState.new()
	rival.setup(1, DuelFixture.SHADOW, DuelFixture.CONFIG)
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	var pose: RigPose = RigPose.new()
	solver.solve(fighter, rival, pose)
	var rig: FighterRig = FighterRig.new()
	rig.build(data, costume)
	rig.body_category = &"guard"
	for tick in GUARD_SETTLE_TICKS:
		rig.apply(pose, 1, 1.0 / 60.0)
	return rig


func _assert_one_texel_per_pixel_on_the_ankles(rig: FighterRig, label: String) -> void:
	var drawn: DrawnBody = rig._drawn
	assert_true(drawn != null and drawn.showing(), "%s shows a frame in guard" % label)
	if drawn == null or not drawn.showing():
		return
	var net: Vector2 = (rig.get_transform() * drawn.get_transform()).get_scale() / EFFECTS.units_per_pixel
	assert_almost(net.x, 1.0, 0.0001, "%s frame width is one texel per pixel" % label)
	assert_almost(net.y, 1.0, 0.0001, "%s frame height is one texel per pixel" % label)
	var frame: BodyFrame = drawn.frame_set.frames[drawn.current]
	var to_screen: Transform2D = rig.get_transform() * drawn.get_transform() * Transform2D(0.0, drawn.offset)
	var frame_foot: Vector2 = to_screen * (frame.pivot + Vector2(0.0, frame.foot_drop))
	var ankle: float = maxf((rig._bones["boot_front"] as Node2D).position.y, (rig._bones["boot_back"] as Node2D).position.y)
	var live_ankle: Vector2 = rig.get_transform() * Vector2(0.0, ankle)
	var gap: float = absf(frame_foot.y - live_ankle.y) / EFFECTS.units_per_pixel
	assert_true(gap <= 1.0, "%s painted feet %.2f px from the live ankles" % [label, gap])


func test_scaled_characters_show_one_texel_per_pixel_on_the_live_ankles() -> void:
	for id in SCALED_CAST:
		var data: CharacterData = CharacterRoster.character(id)
		assert_ne(data.art.dim("scale"), 1.0, "%s has its own scale" % id)
		var rig: FighterRig = _guard_rig(data, data.costumes[0])
		_assert_one_texel_per_pixel_on_the_ankles(rig, id)
		rig.free()


func test_protagonist_on_the_heron_body_keeps_one_texel_per_pixel() -> void:
	var campaign: StoryCampaign = StoryCampaign.create("Teste", 0, HERON_STYLE, 0, 0, 1)
	var data: CharacterData = campaign.protagonist()
	assert_almost(data.art.dim("scale"), 0.98, 0.0001)
	var rig: FighterRig = _guard_rig(data, campaign.appearance())
	_assert_one_texel_per_pixel_on_the_ankles(rig, "protagonist on the heron body")
	rig.free()


func test_every_cloth_follows_the_dynamic_tip_chosen_by_the_author() -> void:
	var approved: Dictionary = {
		&"shadow": {"cape": 0.75}, &"awakened_shadow": {"cape": 0.75}, &"mirror": {"cape": 0.75}, &"sovereign": {"cape": 0.75},
		&"ember": {"sash": 0.5}, &"reaper": {"sash": 0.5}, &"heron": {"scarf": 0.5},
	}
	for id in CharacterRoster.IDS + [&"awakened_shadow", &"holster", &"foretold_eclipse"]:
		var frames: BodyFrameSet = CharacterRoster.character(id).art.body_frames
		if frames == null:
			continue
		assert_eq(frames.painted_cloth, approved.get(id, {}), String(id))


func test_an_arm_cut_keeps_the_frame_and_a_leg_cut_returns_to_the_mannequin() -> void:
	var rig: FighterRig = _caped_rig({})
	rig.sever(MoveData.Limb.ARM, true)
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	assert_true(rig.drawn_body_shown(), "the arms are rig pieces, the frame stays")
	rig.sever(MoveData.Limb.LEG, true)
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	assert_false(rig.drawn_body_shown())
	rig.restore()
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	assert_true(rig.drawn_body_shown())
	rig.free()


func test_every_drawn_frame_carries_its_anatomical_anchors() -> void:
	var checked: int = 0
	for id in CharacterRoster.IDS + [&"awakened_shadow", &"holster", &"foretold_eclipse"]:
		var frames: BodyFrameSet = CharacterRoster.character(id).art.body_frames
		if frames == null:
			continue
		for frame in frames.frames:
			var size: Vector2 = Vector2(frame.texture.get_width(), frame.texture.get_height())
			var label: String = "%s/%s" % [id, frame.id]
			for point: Vector2 in [frame.neck, frame.eye, frame.shoulder_front, frame.shoulder_back]:
				assert_true(point != Vector2.ZERO and Rect2(Vector2.ZERO, size).grow(1.0).has_point(point), "%s anchor %s inside the frame" % [label, point])
			var down: Vector2 = Vector2.DOWN.rotated(frame.key[0])
			if KNOWN_INVERTED_TORSO_KEY.has(label):
				down = -down
			assert_gt((frame.shoulder_front - frame.neck).dot(down), 0.0, "%s front shoulder below the neck along the torso" % label)
			assert_gt((frame.shoulder_back - frame.neck).dot(down), 0.0, "%s back shoulder below the neck along the torso" % label)
			if KNOWN_INVERTED_TORSO_KEY.has(label):
				assert_lt((frame.eye - frame.neck).dot(down), 0.0, "%s eye above the neck once the inverted torso key is flipped" % label)
			else:
				assert_lt((frame.eye - frame.neck).dot(down), 0.0, "%s eye above the neck along the torso" % label)
			checked += 1
	assert_eq(checked, 250)


func test_an_anchor_converts_to_the_rig_through_the_frame_pivot_and_texel() -> void:
	var frames: BodyFrameSet = _frames_with([PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0])])
	frames.frames[0].pivot = Vector2(10.0, 40.0)
	frames.frames[0].neck = Vector2(12.0, 14.0)
	var body: DrawnBody = DrawnBody.new()
	body.setup(frames, 0.5, null, [], 1.25)
	body.current = 0
	body.position = Vector2(3.0, -7.0)
	assert_eq(body.anchor_point(frames.frames[0].pivot), body.position)
	var expected: Vector2 = body.position + Vector2(2.0, -26.0) * body.frame_texel()
	assert_true(body.anchor(&"neck").is_equal_approx(expected))
	assert_almost(body.frame_texel(), 0.4)
	body.free()


func test_a_head_cut_clips_the_drawn_head_at_the_neck_instead_of_dropping_the_frame() -> void:
	var rig: FighterRig = _caped_rig({})
	assert_true(rig.art.drawn_head)
	var shared: Material = rig._drawn.material
	rig.sever(MoveData.Limb.HEAD, true)
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	assert_true(rig.drawn_body_shown(), "the frame stays after a head cut")
	assert_true(rig._drawn.neck_cut)
	assert_true(rig._drawn.material != shared, "the neck plane never clips the rig pieces")
	assert_true((rig._drawn.material as ShaderMaterial).get_shader_parameter(&"clip2_enabled"))
	var copy: FighterRig = FighterRig.new()
	copy.build(rig.character, rig.costume)
	copy.copy_state_from(rig)
	assert_true(copy._drawn.neck_cut, "finisher copies reproduce the head cut")
	copy.free()
	rig.restore()
	assert_false(rig._drawn.neck_cut)
	assert_true(rig._drawn.material == rig.shader_material, "restore hands the shared body material back")
	assert_ne((rig._drawn.material as ShaderMaterial).get_shader_parameter(&"clip2_enabled"), true)
	rig.free()


func _assert_body_colors(rig: FighterRig, label: String) -> void:
	var drawn: ShaderMaterial = rig._drawn.material as ShaderMaterial
	for parameter in [&"palette", &"ramp", &"ramp_slots"]:
		assert_eq(drawn.get_shader_parameter(parameter), rig.shader_material.get_shader_parameter(parameter), "%s: %s" % [label, parameter])
	assert_true(drawn.get_shader_parameter(&"palette") != null, label)


func _behead(rig: FighterRig, label: String) -> void:
	rig.sever(MoveData.Limb.HEAD, true)
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	assert_true(rig._drawn.neck_cut, label)
	_assert_body_colors(rig, label + " cut")
	rig.restore()
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	assert_true(rig.drawn_body_shown(), label + " the drawn body is back")
	assert_true(rig._drawn.material == rig.shader_material, label)
	_assert_body_colors(rig, label + " restored")


func test_a_head_cut_keeps_the_palette_and_ramp_of_the_drawn_body() -> void:
	var rig: FighterRig = _caped_rig({})
	_behead(rig, "live cut")
	rig.free()


func test_the_replay_shows_the_beheaded_fighter_in_colour_again() -> void:
	var rig: FighterRig = _caped_rig({})
	rig.sever(MoveData.Limb.HEAD, true)
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	rig.set_flash(0.5)
	assert_almost((rig._drawn.material as ShaderMaterial).get_shader_parameter(&"flash"), 0.5, 0.001, "the neck material follows the body while cut")
	rig.set_flash(0.0)
	rig.restore()
	rig.apply(RigPose.new(), 1, 1.0 / 60.0)
	_assert_body_colors(rig, "replay")
	var copy: FighterRig = FighterRig.new()
	copy.build(rig.character, rig.costume)
	rig.sever(MoveData.Limb.HEAD, true)
	copy.follow_rig(rig)
	_assert_body_colors(copy, "a rig following a beheaded one")
	copy.free()
	rig.free()


func test_two_gallery_executions_in_a_row_keep_the_victim_in_colour() -> void:
	var rig: FighterRig = _caped_rig({})
	_behead(rig, "first execution")
	_behead(rig, "second execution")
	rig.free()


func test_no_fighter_script_copies_the_body_material() -> void:
	var folder: String = "res://presentation/fighters/"
	for file in DirAccess.get_files_at(folder):
		if not file.ends_with(".gd"):
			continue
		var source: String = FileAccess.get_file_as_string(folder + file)
		assert_false(source.contains("shader_material.duplicate("), "%s builds body materials with _body_material, never by copy" % file)


func test_the_reaction_category_comes_first_and_the_state_category_is_the_reserve() -> void:
	var frames: BodyFrameSet = BodyFrameSet.new()
	frames.frames.append(_frame(&"guard", PackedFloat32Array([0, 0, 0, 0, 0, 0])))
	frames.frames.append(_frame(&"hit", PackedFloat32Array([0.5, 0, 0, 0, 0, 0])))
	var near_both: PackedFloat32Array = PackedFloat32Array([0.4, 0, 0, 0, 0, 0])
	assert_eq(frames.nearest(near_both, -1, &"guard", &"hit"), 0, "the clip category wins even when the reserve is closer")
	var far_from_guard: PackedFloat32Array = PackedFloat32Array([1.2, 0, 0, 0, 0, 0])
	assert_eq(frames.nearest(far_from_guard, -1, &"guard"), -1, "without a reserve the pose falls to the mannequin")
	assert_eq(frames.nearest(far_from_guard, -1, &"guard", &"hit"), 1, "the state category catches the pose")
	assert_true(frames.accepts(1, far_from_guard, &"guard", &"hit"))
	assert_false(frames.accepts(1, far_from_guard, &"guard"))
	assert_eq(frames.nearest(far_from_guard, -1, &"guard", BodyFrameSet.MANNEQUIN), -1, "a mannequin reserve adds nothing")
