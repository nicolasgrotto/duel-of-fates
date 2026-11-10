extends TestCase

const BASE_ART: String = "res://assets/characters/guardian/art.tres"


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


func _frames_with(keys: Array) -> BodyFrameSet:
	var frames: BodyFrameSet = BodyFrameSet.new()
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
	frames.baked_parts = PackedStringArray(["hood"])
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
	assert_eq(frames.nearest(key, -1, &"dodge"), 1, "a category without frames falls back to every frame")
	var fighter: FighterState = FighterState.new()
	fighter.state = FighterState.State.IDLE
	assert_eq(BodyFrameSet.category_for(fighter), &"guard")
	fighter.state = FighterState.State.HEAVY_ATTACK
	assert_eq(BodyFrameSet.category_for(fighter), &"attack")
	fighter.state = FighterState.State.JUMPING
	assert_eq(BodyFrameSet.category_for(fighter), &"")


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
