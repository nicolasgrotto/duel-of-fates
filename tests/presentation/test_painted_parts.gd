extends TestCase

const BASE_ART: String = "res://assets/characters/guardian/art.tres"
const VARIANT_ART: String = "res://assets/characters/guardian_hybrid/art.tres"


func _guardian_with(art_path: String) -> CharacterData:
	var data: CharacterData = (load(CharacterRoster.path(&"guardian")) as CharacterData).duplicate()
	data.art = load(art_path) as FighterArt
	return data


func test_variant_art_keeps_the_identity_of_its_base() -> void:
	var base: FighterArt = load(BASE_ART) as FighterArt
	var variant: FighterArt = load(VARIANT_ART) as FighterArt
	assert_true(variant.base_art != null, "the variant points to the art it came from")
	assert_eq(variant.identity(), base)
	assert_eq(base.identity(), base)


func test_shared_base_art_still_finds_the_top_down_sprite() -> void:
	var holster: CharacterData = load(CharacterRoster.path(&"holster")) as CharacterData
	var look: InfiltrationLook = BlasterOpsTraining.look(holster)
	assert_eq(look.character_id, &"guardian", "fighters on the guardian base keep its top-down sprite")


func test_painted_hilt_follows_the_hands() -> void:
	var data: CharacterData = _guardian_with(VARIANT_ART)
	var rig: FighterRig = FighterRig.new()
	rig.build(data, data.costumes[0])
	assert_true(data.art.has_part(FighterRig.PAINTED_HILT))
	var painted: Sprite2D = rig._hilt._painted
	assert_true(painted != null, "the hilt uses the painted part")
	assert_eq(painted.material, rig.shader_material, "the hilt takes the costume palette")
	var pose: RigPose = RigPose.new()
	rig.apply(pose, 1, 1.0 / 60.0)
	var middle: Vector2 = rig._hilt.geometry.hilt_from.lerp(rig._hilt.geometry.hilt_to, 0.5)
	assert_true(painted.position.distance_to(middle) < 0.01, "the part sits on the middle of the grip")
	assert_true(absf(painted.rotation - (rig._hilt.geometry.hilt_to - rig._hilt.geometry.hilt_from).angle()) < 0.001)
	rig.set_blade_out(true)
	rig.apply(pose, 1, 1.0 / 60.0)
	assert_false(painted.visible, "the hilt hides with the blade thrown")
	rig.free()


func test_code_hilt_stays_when_the_art_has_no_painted_part() -> void:
	var data: CharacterData = _guardian_with(BASE_ART)
	var rig: FighterRig = FighterRig.new()
	rig.build(data, data.costumes[0])
	assert_true(rig._hilt._painted == null)
	rig.free()


func test_variant_parts_use_only_the_palette_slots() -> void:
	var variant: FighterArt = load(VARIANT_ART) as FighterArt
	for part in ["head", "hair", "torso", "skirt", "hilt"]:
		var image: Image = (variant.textures[part] as Texture2D).get_image()
		image.decompress()
		for y in image.get_height():
			for x in image.get_width():
				var texel: Color = image.get_pixel(x, y)
				if texel.a == 0.0:
					continue
				assert_eq(texel.a, 1.0, "%s has no partial alpha" % part)
				var slot: float = texel.g * 7.0
				assert_true(absf(slot - roundf(slot)) < 0.02, "%s stores a whole slot index" % part)
