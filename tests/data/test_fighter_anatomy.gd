extends TestCase

const P18: Array[StringName] = [&"guardian", &"elder", &"foretold", &"holster", &"shadow", &"awakened_shadow", &"bastion", &"forge", &"mirror", &"sovereign", &"lance", &"echo", &"ember", &"heron", &"wasp", &"reaper", &"corsair", &"lynx"]
const SLIM_SHOULDER_LIMIT: float = 10.5
const MEDIUM_SHOULDER_LIMIT: float = 12.0
const MUSCULAR_SHOULDER_LIMIT: float = 14.0


static func body_type_from_source(art: FighterArt) -> FighterAnatomy.BodyType:
	var shoulder: float = art.dim("shoulder_half")
	if shoulder <= SLIM_SHOULDER_LIMIT:
		return FighterAnatomy.BodyType.SLIM
	if shoulder <= MEDIUM_SHOULDER_LIMIT:
		return FighterAnatomy.BodyType.MEDIUM
	if shoulder <= MUSCULAR_SHOULDER_LIMIT:
		return FighterAnatomy.BodyType.MUSCULAR
	return FighterAnatomy.BodyType.ROBUST


func test_every_fighter_of_p18_has_its_own_profile() -> void:
	for id in P18:
		var data: CharacterData = load(CharacterRoster.path(id)) as CharacterData
		assert_true(data.anatomy != null, String(id))
		assert_eq(data.anatomy.resource_path, "res://data/anatomy/%s.tres" % id, String(id))
		assert_true(FighterAnatomy.BodyType.values().has(data.anatomy.body_type), String(id))


func test_body_type_follows_the_source_shoulder() -> void:
	for id in P18:
		var data: CharacterData = load(CharacterRoster.path(id)) as CharacterData
		assert_eq(data.anatomy.body_type, body_type_from_source(data.art), String(id))


func test_profile_reproduces_the_current_arms() -> void:
	for id in P18:
		var data: CharacterData = load(CharacterRoster.path(id)) as CharacterData
		var anatomy: FighterAnatomy = data.anatomy
		assert_eq(anatomy.upper_arm_px, _painted_rows(data.art.textures["upper_arm"]), String(id))
		assert_eq(anatomy.forearm_px, _painted_rows(data.art.textures["forearm"]), String(id))
		assert_eq(anatomy.hand_px, Vector2i((data.art.textures["hand"] as Texture2D).get_size()), String(id))
		assert_eq(anatomy.shoulder_front_fallback, FighterAnatomy.of(null).shoulder_front_fallback, String(id))
		assert_eq(anatomy.shoulder_back_fallback, FighterAnatomy.of(null).shoulder_back_fallback, String(id))
		assert_eq(anatomy.grip_adjust, Vector2.ZERO, String(id))


func test_the_eclipse_variant_shares_the_foretold_profile() -> void:
	var eclipse: CharacterData = CharacterRoster.character(&"foretold_eclipse")
	assert_eq(eclipse.anatomy, CharacterRoster.character(&"foretold").anatomy)


func test_protagonist_inherits_the_profile_of_the_style() -> void:
	for style in StoryCampaign.CAMPAIGN.styles.size():
		var campaign: StoryCampaign = StoryCampaign.create("Teste", 0, style, 0, 0, 1)
		var source: CharacterData = CharacterRoster.character(StoryCampaign.CAMPAIGN.styles[style].character.id)
		assert_eq(campaign.protagonist().anatomy, source.anatomy, "style %s" % StoryCampaign.CAMPAIGN.styles[style].id)


func test_shoulder_reads_the_fallback_of_the_profile() -> void:
	var data: CharacterData = CharacterRoster.character(&"guardian")
	var pose: RigPose = RigPose.new()
	var shifted: FighterAnatomy = data.anatomy.duplicate() as FighterAnatomy
	shifted.shoulder_front_fallback += Vector2(1.0, 0.0)
	var base: Vector2 = ArmGeometry.shoulder(pose, data.art, true, data.anatomy)
	assert_almost(ArmGeometry.shoulder(pose, data.art, true, shifted).x - base.x, 1.0, 0.001)
	assert_eq(ArmGeometry.shoulder(pose, data.art, true), base)


func _painted_rows(texture: Texture2D) -> int:
	var image: Image = texture.get_image()
	var rows: int = 0
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.0:
				rows += 1
				break
	return rows
