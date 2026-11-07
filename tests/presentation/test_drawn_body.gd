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
	probe.free()
	var rig: FighterRig = _rig_with(_frames_with([key]))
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
