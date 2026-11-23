class_name FighterRig
extends Node2D

const SEVERED: StringName = &"severed"
const BACK_HAND_DEPTH: int = -8
const MATERIAL_SHADER: Shader = preload("res://presentation/fighters/fighter_material.gdshader")
const FACE_LIGHT_SHADER: Shader = preload("res://presentation/fighters/fighter_material_face_light.gdshader")
const EFFECTS: EffectsConfig = preload("res://data/balance/effects_config.tres")
const PALETTE: UiPalette = preload("res://ui/palette.tres")
const HILTS: HiltCatalog = preload("res://data/hilts/hilt_catalog.tres")
const PAINTED_HILT: String = "hilt"
const LIMB_BONES: Dictionary = {
	MoveData.Limb.ARM: ["forearm_", "hand_"],
	MoveData.Limb.LEG: ["shin_", "boot_"],
}
const BACK_SHADE: Color = Color(0.68, 0.68, 0.72)
const BODY_DEPTH: int = 32
const WOUND_SHADE: Color = Color(0.78, 0.72, 0.72)
const LEG_PREFER: Vector2 = Vector2(1.0, 0.1)
const HEAD_PARTS: Array[String] = ["head", "hair", "beard", "hood", "mask"]
const HAIR_PREFIX: String = "hair_"
const INTRO_HOOD: String = "hood"
const INTRO_CLOAK: String = "cape"
const BEARD_PREFIX: String = "beard_"
const HAIR_DEPTH: int = 8
const BEARD_DEPTH: int = 9
const EYE_OFFSET: Vector2 = Vector2(6.0, -15.3)
const DYNAMIC_PARAMETERS: Array[StringName] = [&"flash", &"clip_enabled", &"clip_point", &"clip_normal", &"charred", &"xray"]

var art: FighterArt
var character: CharacterData
var costume: CostumeData
var frame_set: BodyFrameSet
var shader_material: ShaderMaterial
var prosthetic_material: ShaderMaterial
var reflection_material: ShaderMaterial
var pelvis_point: Vector2 = Vector2.ZERO
var front_foot: Vector2 = Vector2.ZERO
var back_foot: Vector2 = Vector2.ZERO
var visible_parts: PackedStringArray = []
var floor_y: float = 0.0
var wind: float = 0.0

var _skeleton: Skeleton2D
var _bones: Dictionary = {}
var _sprites: Dictionary = {}
var _cloths: Array[ClothStrip] = []
var _cloth_anchors: Array[String] = []
var _hilt: HiltView
var _sidearm: SidearmView
var _carried_blaster: CarriedBlasterView
var _marks: CutMarks
var _cuts: Array[String] = []
var _layers: Array[CanvasItem] = []
var _lost_main_hand: bool = false
var _missing: MoveData.Limb = MoveData.Limb.NONE
var _wound: FighterState.Wound = FighterState.Wound.NONE
var _open_hand: bool = false
var _back_arm_in_front: bool = false
var _elbow_branches: Dictionary = {"front": 0, "back": 0}
var _intro_hood: Sprite2D
var _intro_cloak: ClothStrip
var _drawn: DrawnBody
var _painted: Array[CanvasItem] = []
var _cloth_painted: Dictionary = {}
var _drawn_material: ShaderMaterial
var body_category: StringName = &""
var body_reserve: StringName = &""

var chest: Vector2 = Vector2.ZERO
var head_base: Vector2 = Vector2.ZERO
var front_hand: Vector2 = Vector2.ZERO
var back_hand: Vector2 = Vector2.ZERO
var front_elbow: Vector2 = Vector2.ZERO
var front_knee: Vector2 = Vector2.ZERO
var back_elbow: Vector2 = Vector2.ZERO
var back_knee: Vector2 = Vector2.ZERO
var head_rotation: float = 0.0


func build(data: CharacterData, look: CostumeData) -> void:
	character = data
	art = data.art
	costume = look
	visible_parts = costume.parts_for(art)
	frame_set = art.frames_for(costume)
	shader_material = _body_material(false)
	prosthetic_material = _body_material(true)
	reflection_material = _body_material(false, MATERIAL_SHADER)
	scale = Vector2.ONE * art.dim("scale")
	z_index = BODY_DEPTH
	_skeleton = Skeleton2D.new()
	add_child(_skeleton)
	for bone_name in ["pelvis", "torso", "head", "chest", "shoulder_front", "shoulder_back",
			"upper_arm_front", "forearm_front", "hand_front", "upper_arm_back", "forearm_back", "hand_back",
			"thigh_front", "shin_front", "boot_front", "thigh_back", "shin_back", "boot_back"]:
		var bone: Bone2D = Bone2D.new()
		bone.name = bone_name
		bone.set_autocalculate_length_and_angle(false)
		bone.set_length(1.0)
		bone.rest = Transform2D.IDENTITY
		_skeleton.add_child(bone)
		_bones[bone_name] = bone
	_add_cloths("back")
	_add_sprite("thigh_back", "thigh", -12, BACK_SHADE)
	_add_sprite("shin_back", "shin", -12, BACK_SHADE)
	_add_sprite("shin_back", "knee", -11, BACK_SHADE)
	_add_sprite("boot_back", "boot", -11, BACK_SHADE)
	_add_sprite("upper_arm_back", "upper_arm", -10, BACK_SHADE)
	_add_sprite("shoulder_back", "pad", -9, BACK_SHADE)
	_add_sprite("forearm_back", "forearm", -9, BACK_SHADE)
	_add_sprite("hand_back", "hand", -8, BACK_SHADE)
	_add_sprite("torso", "torso", 0, Color.WHITE)
	_add_sprite("thigh_front", "thigh", 2, Color.WHITE)
	_add_sprite("shin_front", "shin", 3, Color.WHITE)
	_add_sprite("shin_front", "knee", 3, Color.WHITE)
	_add_sprite("boot_front", "boot", 3, Color.WHITE)
	_add_cloths("front")
	_add_sprite("torso", "plate", 1, Color.WHITE)
	_add_sprite("chest", "collar", 6, Color.WHITE)
	_add_sprite("chest", "neckerchief", 6, Color.WHITE)
	for i in HEAD_PARTS.size():
		_add_sprite("head", HEAD_PARTS[i], 7 + i, Color.WHITE)
	for part in art.textures.keys():
		if part.begins_with(HAIR_PREFIX):
			_add_sprite("head", part, HAIR_DEPTH, Color.WHITE)
		elif part.begins_with(BEARD_PREFIX):
			_add_sprite("head", part, BEARD_DEPTH, Color.WHITE)
	_add_sprite("upper_arm_front", "upper_arm", 11, Color.WHITE)
	_add_sprite("shoulder_front", "pad", 12, Color.WHITE)
	var forearm: String = "forearm_front" if art.has_part("forearm_front") else "forearm"
	_add_sprite("forearm_front", forearm, 13, Color.WHITE)
	_add_sprite("hand_front", "hand", 15, Color.WHITE)
	_hilt = HiltView.new()
	_hilt.z_index = 14
	_hilt.setup(data.weapon, costume, HILTS.design_for(data.id))
	if art.has_part(PAINTED_HILT):
		_hilt.use_painted(art.canvas_texture(PAINTED_HILT), art.pivot(PAINTED_HILT), 1.0 / art.pixels_per_unit, shader_material)
	add_child(_hilt)
	if data.weapon.sidearm == WeaponData.Sidearm.BLASTER:
		_sidearm = SidearmView.new()
		_sidearm.z_index = BACK_HAND_DEPTH
		_sidearm.setup(costume)
		add_child(_sidearm)
	if data.weapon.sidearm == WeaponData.Sidearm.HOLSTER and data.weapon.blaster != null:
		_carried_blaster = CarriedBlasterView.new()
		_carried_blaster.setup(data.weapon.blaster, shader_material)
		add_child(_carried_blaster)
	_add_drawn_body()
	clear_prosthetics()
	_marks = CutMarks.new()
	_marks.z_index = 16
	add_child(_marks)
	refresh_visibility()


func _add_drawn_body() -> void:
	if frame_set == null or not art.drawn_body or frame_set.frames.is_empty():
		return
	if art.drawn_head and not frame_set.fits(visible_parts):
		return
	var replaced: Array[CanvasItem] = []
	for key in _sprites:
		if _is_painted(String(key).get_slice(":", 1)):
			replaced.append(_sprites[key])
	for cloth in _cloths:
		if cloth.texture != null and _is_painted(_cloth_part(cloth)):
			replaced.append(cloth)
	_painted = replaced
	for cloth in _cloths:
		var fraction: float = frame_set.painted_cloth_fraction(_cloth_part(cloth))
		if fraction > 0.0 and not replaced.has(cloth):
			_cloth_painted[cloth] = fraction
	_drawn = DrawnBody.new()
	_drawn_material = shader_material
	if not art.drawn_head:
		_drawn_material = _body_material(false)
	_drawn.setup(frame_set, 1.0 / art.pixels_per_unit, _drawn_material, replaced, art.dim("scale"))
	_drawn.neck_cut = not art.drawn_head
	add_child(_drawn)


func _is_painted(part: String) -> bool:
	if not art.drawn_head and _is_head_part(part):
		return false
	return frame_set != null and frame_set.is_painted(part)


static func part_shown(item: CanvasItem, painted: bool, frame_shown: bool) -> bool:
	return not item.has_meta(SEVERED) and not (painted and frame_shown)


func refresh_visibility() -> void:
	var frame_shown: bool = drawn_body_shown()
	for item in _painted:
		item.visible = part_shown(item, true, frame_shown)
	for cloth: ClothStrip in _cloth_painted:
		cloth.painted_fraction = _cloth_painted[cloth] if frame_shown else 0.0
	for key in _sprites:
		var sprite: CanvasItem = _sprites[key]
		if sprite.has_meta(SEVERED) and not _painted.has(sprite):
			sprite.visible = part_shown(sprite, false, frame_shown)


func _is_head_part(part: String) -> bool:
	return part in HEAD_PARTS or part.begins_with(HAIR_PREFIX) or part.begins_with(BEARD_PREFIX)


func _cloth_part(cloth: ClothStrip) -> String:
	for spec in art.cloths:
		if art.textures.has(spec["name"]) and art.canvas_texture(spec["name"]) == cloth.texture:
			return spec["name"]
	return ""


func drawn_body_shown() -> bool:
	return _drawn != null and _drawn.showing()


func _add_sprite(bone_name: String, part: String, z: int, shade: Color) -> void:
	if not art.has_part(part):
		return
	var optional: bool = part in ["hair", "beard", "hood", "mask", "pad", "collar", "neckerchief", "knee", "plate"] or part.begins_with(HAIR_PREFIX) or part.begins_with(BEARD_PREFIX)
	if optional and not visible_parts.has(part):
		return
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = art.canvas_texture(part)
	sprite.centered = false
	sprite.offset = -art.pivot(part)
	sprite.scale = Vector2.ONE / art.pixels_per_unit
	sprite.z_index = z
	sprite.self_modulate = shade
	sprite.material = shader_material
	_bones[bone_name].add_child(sprite)
	var key: String = bone_name + ":" + part
	_sprites[key] = sprite


func _add_cloths(layer: String) -> void:
	for spec in art.cloths:
		if spec.get("layer", "front") != layer or not visible_parts.has(spec["name"]):
			continue
		_add_cloth(spec)


func _add_cloth(spec: Dictionary) -> ClothStrip:
	var cloth: ClothStrip = ClothStrip.new()
	cloth.configure(spec, art.canvas_texture(spec["name"]))
	cloth.material = shader_material
	cloth.z_index = -20 if spec.get("layer", "front") == "back" else 4
	add_child(cloth)
	_cloths.append(cloth)
	_cloth_anchors.append(spec.get("anchor", "waist"))
	_layers.clear()
	return cloth


func wear_intro_cloak() -> void:
	if _intro_cloak != null or _intro_hood != null:
		return
	if not visible_parts.has(INTRO_HOOD) and art.has_part(INTRO_HOOD):
		visible_parts.append(INTRO_HOOD)
		_add_sprite("head", INTRO_HOOD, 7 + HEAD_PARTS.find(INTRO_HOOD), Color.WHITE)
		_intro_hood = _sprites["head:" + INTRO_HOOD]
	if not visible_parts.has(INTRO_CLOAK):
		for spec in art.cloths:
			if spec["name"] == INTRO_CLOAK:
				_intro_cloak = _add_cloth(spec)
	_layers.clear()
	refresh_visibility()


func lower_hood(progress: float, offset: Vector2, grid: float) -> void:
	if _intro_hood != null:
		_intro_hood.offset = -art.pivot(INTRO_HOOD) + (offset * progress * art.pixels_per_unit).snapped(Vector2.ONE * grid * art.pixels_per_unit)
		_intro_hood.visible = progress < 1.0


func shed_cloak(fling: Vector2) -> void:
	if _intro_cloak != null:
		_intro_cloak.release(fling)


func fade_intro_cloak(opacity: float) -> void:
	if _intro_cloak != null:
		_intro_cloak.modulate.a = opacity
		_intro_cloak.visible = opacity > 0.0


func remove_intro_cloak() -> void:
	if _intro_hood != null:
		_intro_hood.visible = false
		_sprites.erase("head:" + INTRO_HOOD)
		visible_parts.remove_at(visible_parts.find(INTRO_HOOD))
		_intro_hood.queue_free()
		_intro_hood = null
	if _intro_cloak != null:
		_intro_cloak.visible = false
		var index: int = _cloths.find(_intro_cloak)
		_cloths.remove_at(index)
		_cloth_anchors.remove_at(index)
		_intro_cloak.queue_free()
		_intro_cloak = null
	_layers.clear()
	refresh_visibility()


func apply(pose: RigPose, facing: int, delta: float) -> void:
	var up: Vector2 = Vector2.UP.rotated(pose.torso_angle)
	var torso_length: float = art.dim("torso_length")
	var pelvis: Vector2 = pose.pelvis
	pelvis_point = pelvis
	front_foot = pose.front_foot
	back_foot = pose.back_foot
	chest = pelvis + up * torso_length
	head_base = chest + up * art.dim("neck")
	head_rotation = pose.torso_angle + pose.head_angle
	_place("pelvis", pelvis, 0.0)
	_place("torso", pelvis, pose.torso_angle)
	_place("chest", chest, pose.torso_angle)
	_place("head", head_base, head_rotation)
	var hip_front: Vector2 = pelvis + Vector2(3.0, 0.0)
	var hip_back: Vector2 = pelvis + Vector2(-3.0, 0.0)
	front_knee = _leg("front", hip_front, pose.front_foot)
	back_knee = _leg("back", hip_back, pose.back_foot)
	if _drawn != null:
		_drawn.update_pose(_bones, delta, body_category, body_reserve)
	var front_shoulder: Vector2 = shoulder_point(pose, true)
	var back_shoulder: Vector2 = shoulder_point(pose, false)
	ArmGeometry.constrain(pose, character, PackedVector2Array([front_shoulder, back_shoulder]))
	_place("shoulder_front", front_shoulder, pose.torso_angle)
	_place("shoulder_back", back_shoulder, pose.torso_angle)
	front_hand = pose.grip
	back_hand = pose.off_hand
	front_elbow = _arm("front", front_shoulder, front_hand, pose.front_elbow_hint.rotated(pose.torso_angle))
	back_elbow = _arm("back", back_shoulder, back_hand, pose.back_elbow_hint.rotated(pose.torso_angle))
	_set_back_arm_depth(pose.hand_spacing > 0.0 or ArmGeometry.to_body(back_hand, pose).x > 0.0)
	_set_open_hand(pose.open_hand)
	_hilt.update_pose(pose, front_hand, back_hand)
	if _sidearm != null:
		_sidearm.update_pose(pose)
	if _carried_blaster != null:
		_carried_blaster.update_pose(pose)
	_simulate_cloths(pose, pelvis, facing, delta)
	if _drawn != null:
		refresh_visibility()
	_update_marks(delta)


func shoulder_point(pose: RigPose, front: bool) -> Vector2:
	if drawn_body_shown():
		return _drawn.anchor(&"shoulder_front" if front else &"shoulder_back")
	return ArmGeometry.shoulder(pose, art, front, character.anatomy if character != null else null)


func _set_back_arm_depth(in_front: bool) -> void:
	if _back_arm_in_front == in_front:
		return
	_back_arm_in_front = in_front
	if _sprites.has("forearm_back:forearm"):
		(_sprites["forearm_back:forearm"] as Sprite2D).z_index = 10 if in_front else -9
	if _sprites.has("hand_back:hand"):
		(_sprites["hand_back:hand"] as Sprite2D).z_index = 15 if in_front else BACK_HAND_DEPTH
	if _sidearm != null:
		_sidearm.z_index = 15 if in_front else BACK_HAND_DEPTH
	_layers.clear()


func _set_open_hand(open: bool) -> void:
	if open == _open_hand or not art.has_part("hand_open") or not _sprites.has("hand_back:hand"):
		return
	_open_hand = open
	var part: String = "hand_open" if open else "hand"
	var sprite: Sprite2D = _sprites["hand_back:hand"]
	sprite.texture = art.canvas_texture(part)
	sprite.offset = -art.pivot(part)


func _place(bone_name: String, at: Vector2, angle: float) -> void:
	var bone: Bone2D = _bones[bone_name]
	bone.position = at
	bone.rotation = angle


func _arm(side: String, shoulder: Vector2, hand: Vector2, prefer: Vector2) -> Vector2:
	var upper: float = art.dim("upper_arm")
	var lower: float = art.dim("forearm")
	var family: MotionFamily = character.family if character != null else null
	var elbow: Vector2 = TwoBoneIk.solve(shoulder, hand, upper, lower, prefer) if family == null else TwoBoneIk.solve_held(shoulder, hand, upper, lower, prefer, _elbow_branches[side], family.elbow_hold, family.elbow_switch_spread, family.elbow_hold_strong)
	var branch: int = TwoBoneIk.branch(shoulder, hand, elbow)
	if branch != 0:
		_elbow_branches[side] = branch
	var reach: Vector2 = elbow + (hand - elbow).limit_length(lower)
	_place("upper_arm_" + side, shoulder, (elbow - shoulder).angle())
	_place("forearm_" + side, elbow, (reach - elbow).angle())
	_place("hand_" + side, reach, (reach - elbow).angle())
	return elbow


func _leg(side: String, hip: Vector2, foot: Vector2) -> Vector2:
	var ankle: Vector2 = foot + Vector2(0.0, -art.dim("ankle"))
	var knee: Vector2 = TwoBoneIk.solve(hip, ankle, art.dim("thigh"), art.dim("shin"), LEG_PREFER)
	var reach: Vector2 = knee + (ankle - knee).limit_length(art.dim("shin"))
	_place("thigh_" + side, hip, (knee - hip).angle())
	_place("shin_" + side, knee, (reach - knee).angle())
	_place("boot_" + side, reach, 0.0)
	return knee


func _simulate_cloths(pose: RigPose, pelvis: Vector2, facing: int, delta: float) -> void:
	for i in _cloths.size():
		_cloths[i].floor_y = floor_y
		_cloths[i].wind = wind
		var anchor: Vector2 = _cloth_anchor(_cloth_anchors[i], pose, pelvis)
		_cloths[i].simulate(to_global(anchor), pose.torso_angle * facing, facing, delta)


func _cloth_anchor(anchor: String, pose: RigPose, pelvis: Vector2) -> Vector2:
	match anchor:
		"shoulders":
			return chest + Vector2(-5.0, 3.0).rotated(pose.torso_angle)
		"neck":
			return head_base + Vector2(-5.0, -2.0).rotated(pose.torso_angle)
		"waist_back":
			return pelvis + Vector2(-8.0, -3.0).rotated(pose.torso_angle)
	return pelvis + Vector2(1.0, -3.0).rotated(pose.torso_angle)


func reset_cloths() -> void:
	for cloth in _cloths:
		cloth.reset()


func hilt_segment() -> PackedVector2Array:
	return PackedVector2Array([to_global(_hilt.geometry.hilt_from), to_global(_hilt.geometry.hilt_to)])


func hilt_design() -> HiltDesign:
	return _hilt.design


func hilt_colors() -> PackedColorArray:
	return PackedColorArray([_hilt.metal, _hilt.grip_color])


func hold_borrowed_hilt(shown: bool, from: Vector2 = Vector2.ZERO, to: Vector2 = Vector2.ZERO, colors: PackedColorArray = PackedColorArray(), design: HiltDesign = null) -> void:
	_hilt.borrowed_shown = shown
	if shown:
		_hilt.borrowed_from = from
		_hilt.borrowed_to = to
		_hilt.borrowed_metal = colors[0]
		_hilt.borrowed_grip = colors[1]
		_hilt.borrowed_design = design
	_hilt.queue_redraw()


func set_emitter_glow(amount: float, color: Color) -> void:
	_hilt.emitter_glow = amount
	_hilt.emitter_color = color
	_hilt.queue_redraw()


func set_hilt_button(color: Color) -> void:
	_hilt.button_color = color


func set_blade_out(out: bool) -> void:
	_hilt.hidden_main = out


func set_flash(amount: float) -> void:
	_set_parameter(&"flash", amount)


func costume_ramp() -> PackedColorArray:
	if PaletteRamp.valid(costume.ramp):
		return costume.ramp
	if character != null and not character.costumes.is_empty() and PaletteRamp.valid(character.costumes[0].ramp):
		return character.costumes[0].ramp
	return PackedColorArray()


func _body_material(prosthetic: bool, shader: Shader = null) -> ShaderMaterial:
	var body: ShaderMaterial = ShaderMaterial.new()
	var face_light: bool = shader == null and EFFECTS.skin_light_ceiling > 0.0
	body.shader = shader if shader != null else (FACE_LIGHT_SHADER if face_light else MATERIAL_SHADER)
	if face_light:
		body.set_shader_parameter(&"skin_light_ceiling", EFFECTS.skin_light_ceiling)
	body.set_shader_parameter(&"palette", costume.colors)
	var ramp: PackedColorArray = costume_ramp()
	body.set_shader_parameter(&"ramp", PaletteRamp.knots(costume.colors, ramp))
	body.set_shader_parameter(&"ramp_slots", PaletteRamp.mask(ramp))
	body.set_shader_parameter(&"charred_color", PALETTE.charred_body)
	body.set_shader_parameter(&"xray_color", PALETTE.xray_body)
	body.set_shader_parameter(&"prosthetic", prosthetic)
	body.set_shader_parameter(&"prosthetic_color", PALETTE.prosthetic_metal)
	return body


func set_clip(enabled: bool, point: Vector2 = Vector2.ZERO, normal: Vector2 = Vector2.DOWN) -> void:
	_set_parameter(&"clip_enabled", enabled)
	_set_parameter(&"clip_point", point)
	_set_parameter(&"clip_normal", normal)


func set_second_clip(enabled: bool, point: Vector2 = Vector2.ZERO, normal: Vector2 = Vector2.DOWN) -> void:
	_set_parameter(&"clip2_enabled", enabled)
	_set_parameter(&"clip2_point", point)
	_set_parameter(&"clip2_normal", normal)


func set_charred(amount: float) -> void:
	_set_parameter(&"charred", amount)


func set_xray(amount: float) -> void:
	_set_parameter(&"xray", amount)


func show_hilt(shown: bool) -> void:
	_hilt.visible = shown and not _lost_main_hand


func set_prosthetic(limb: MoveData.Limb, front: bool) -> void:
	var side: String = "front" if front else "back"
	for prefix in LIMB_BONES.get(limb, []):
		for key in _sprites:
			if key.begins_with(prefix + side + ":"):
				_sprites[key].material = prosthetic_material


func clear_prosthetics() -> void:
	for key in _sprites:
		_sprites[key].material = shader_material
	if costume.prosthetic_arm:
		set_prosthetic(MoveData.Limb.ARM, true)


func skeleton_lines() -> PackedVector2Array:
	var hip: Vector2 = pelvis_point
	var neck: Vector2 = head_base
	return PackedVector2Array([
		hip, chest, chest, neck,
		chest, front_elbow, front_elbow, front_hand, chest, back_elbow, back_elbow, back_hand,
		hip, front_knee, front_knee, front_foot, hip, back_knee, back_knee, back_foot,
	])


func _set_parameter(parameter: StringName, value: Variant) -> void:
	shader_material.set_shader_parameter(parameter, value)
	prosthetic_material.set_shader_parameter(parameter, value)
	reflection_material.set_shader_parameter(parameter, value)
	if _drawn_material != null and _drawn_material != shader_material and not String(parameter).begins_with("clip2"):
		_drawn_material.set_shader_parameter(parameter, value)


func set_wound(wound: FighterState.Wound) -> void:
	if wound == _wound:
		return
	_wound = wound
	var arm: bool = wound == FighterState.Wound.ARM
	var leg: bool = wound == FighterState.Wound.LEG
	for key in _sprites:
		var sprite: Sprite2D = _sprites[key]
		var on_arm: bool = key.begins_with("forearm_front") or key.begins_with("upper_arm_front")
		var on_leg: bool = key.begins_with("shin_front") or key.begins_with("thigh_front")
		if (arm and on_arm) or (leg and on_leg):
			sprite.self_modulate = WOUND_SHADE
		elif on_arm or on_leg:
			sprite.self_modulate = Color.WHITE


func sever(limb: MoveData.Limb, front: bool) -> void:
	if limb == MoveData.Limb.NONE:
		return
	_missing = limb
	var side: String = "front" if front else "back"
	var severed: String = "head"
	match limb:
		MoveData.Limb.ARM:
			severed = "arm_" + side
		MoveData.Limb.LEG:
			severed = "leg_" + side
	if not _cuts.has(severed):
		_cuts.append(severed)
	_apply_cuts()
	_marks.start_cut()


func copy_state_from(source: FighterRig) -> void:
	for key in _sprites:
		if source._sprites.has(key) and source._sprites[key].material == source.prosthetic_material:
			_sprites[key].material = prosthetic_material
	follow_rig(source)
	if _drawn != null and source._drawn != null:
		_drawn.follow(source._drawn)
	refresh_visibility()


func follow_rig(source: FighterRig) -> void:
	body_category = source.body_category
	body_reserve = source.body_reserve
	set_wound(source._wound)
	if _cuts == source._cuts:
		return
	_missing = source._missing
	_cuts = source._cuts.duplicate()
	_apply_cuts()


func _apply_cuts() -> void:
	var hidden_bones: Array[String] = []
	for cut in _cuts:
		match cut:
			"arm_front", "arm_back":
				var arm_side: String = cut.trim_prefix("arm_")
				hidden_bones.append_array(["forearm_" + arm_side, "hand_" + arm_side])
			"leg_front", "leg_back":
				var leg_side: String = cut.trim_prefix("leg_")
				hidden_bones.append_array(["shin_" + leg_side, "boot_" + leg_side])
			"head":
				hidden_bones.append("head")
	for key in _sprites:
		for bone_name in hidden_bones:
			if key.begins_with(bone_name + ":"):
				_sprites[key].set_meta(SEVERED, true)
	if _drawn != null:
		_drawn.blocked = _cuts.any(func(cut: String) -> bool: return cut.begins_with("leg_"))
		if _cuts.has("head"):
			_cut_drawn_head()
	refresh_visibility()
	_lost_main_hand = _cuts.has("arm_front")
	_hilt.visible = not _lost_main_hand


func _cut_drawn_head() -> void:
	if _drawn.neck_cut:
		return
	if _drawn_material == shader_material:
		_drawn_material = _neck_material()
		_drawn.material = _drawn_material
	_drawn.neck_cut = true


func _neck_material() -> ShaderMaterial:
	var neck: ShaderMaterial = _body_material(false)
	for parameter in DYNAMIC_PARAMETERS:
		neck.set_shader_parameter(parameter, shader_material.get_shader_parameter(parameter))
	return neck


func lost_main_hand() -> bool:
	return _lost_main_hand


func restore() -> void:
	_missing = MoveData.Limb.NONE
	_cuts.clear()
	_lost_main_hand = false
	_marks.clear()
	for key in _sprites:
		_sprites[key].visible = true
		_sprites[key].remove_meta(SEVERED)
	if _drawn != null:
		_drawn.blocked = false
		if art.drawn_head and _drawn.neck_cut:
			_drawn.neck_cut = false
			_drawn_material = shader_material
			_drawn.material = shader_material
	_hilt.visible = true
	refresh_visibility()


func _update_marks(delta: float) -> void:
	_marks.cuts.clear()
	for cut in _cuts:
		match cut:
			"arm_front":
				_marks.cuts.append(PackedVector2Array([front_elbow, front_hand - front_elbow]))
			"arm_back":
				_marks.cuts.append(PackedVector2Array([back_elbow, back_hand - back_elbow]))
			"leg_front":
				_marks.cuts.append(PackedVector2Array([front_knee, Vector2.DOWN]))
			"leg_back":
				_marks.cuts.append(PackedVector2Array([back_knee, Vector2.DOWN]))
			"head":
				_marks.cuts.append(PackedVector2Array([head_base, head_base - chest]))
	_marks.wound.clear()
	match _wound:
		FighterState.Wound.ARM:
			_marks.wound.append_array([front_elbow, front_hand])
		FighterState.Wound.LEG:
			_marks.wound.append_array([front_knee, _bones["boot_front"].position])
	_marks.advance(delta)


func severed_parts(limb: MoveData.Limb) -> Array[String]:
	match limb:
		MoveData.Limb.ARM:
			return ["forearm", "hand"]
		MoveData.Limb.LEG:
			return ["shin", "boot"]
		MoveData.Limb.HEAD:
			var parts: Array[String] = ["head"]
			for part in ["hair", "beard", "hood", "mask"]:
				if visible_parts.has(part):
					parts.append(part)
			return parts
	return []


func limb_anchor(limb: MoveData.Limb, front: bool = true) -> Vector2:
	match limb:
		MoveData.Limb.ARM:
			return front_elbow if front else back_elbow
		MoveData.Limb.LEG:
			return front_knee if front else back_knee
	return head_base


func eye_position() -> Vector2:
	if drawn_body_shown():
		return _drawn.anchor(&"eye")
	return head_base + (EYE_OFFSET * art.dim("head")).rotated(head_rotation)


func paints_eye_glyph() -> bool:
	return drawn_body_shown() and _drawn.frame_set.frames[_drawn.current].eye_glyph


func shows_eyes() -> bool:
	if not character.eclipse_eyes or visible_parts.has("mask") or _missing == MoveData.Limb.HEAD:
		return false
	return not drawn_body_shown() or _drawn.frame_set.frames[_drawn.current].eye_visible


func draw_reflection(canvas: CanvasItem, flip: Transform2D, tint: Color) -> void:
	if _layers.is_empty():
		_build_layers()
	for node in _layers:
		if not node.is_visible_in_tree():
			continue
		if node is ClothStrip:
			canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
			(node as ClothStrip).draw_into(canvas, flip, tint * node.modulate)
		else:
			var sprite: Sprite2D = node
			canvas.draw_set_transform_matrix(flip * sprite.get_global_transform() * Transform2D(0.0, sprite.offset))
			canvas.draw_texture((sprite.texture as CanvasTexture).diffuse_texture, Vector2.ZERO, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


func _build_layers() -> void:
	var entries: Array = []
	for key in _sprites:
		entries.append([_sprites[key].z_index, _sprites[key]])
	for cloth in _cloths:
		entries.append([cloth.z_index, cloth])
	if _drawn != null:
		entries.append([_drawn.z_index, _drawn])
	entries.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for entry in entries:
		_layers.append(entry[1])


func sprite_snapshots() -> Array:
	var shots: Array = []
	for key in _sprites:
		var sprite: Sprite2D = _sprites[key]
		if sprite.is_visible_in_tree():
			shots.append([sprite.texture, sprite.get_global_transform() * Transform2D(0.0, sprite.offset)])
	if _drawn != null and _drawn.is_visible_in_tree():
		shots.append([_drawn.texture, _drawn.get_global_transform() * Transform2D(0.0, _drawn.offset)])
	return shots
