extends TestCase

const PORTRAIT: ProtagonistPortrait = preload("res://data/story/protagonist_portrait.tres")
const SLOT_SCALE: float = 7.0


func _data() -> CampaignData:
	return StoryCampaign.CAMPAIGN


func test_every_option_has_a_layer_or_an_absence_rule() -> void:
	assert_true(PORTRAIT.base != null)
	for outfit in _data().outfits:
		assert_true(PORTRAIT.outfits.get(outfit.id) != null, String(outfit.id))
	for style in _data().hair_styles:
		assert_eq(style.is_empty(), not PORTRAIT.hair_styles.has(style), "hair %s" % style)
	for style in _data().beard_styles:
		assert_eq(style.is_empty(), not PORTRAIT.beards.has(style), "beard %s" % style)
	assert_eq(PORTRAIT.outfits.size() + PORTRAIT.hair_styles.size() + PORTRAIT.beards.size() + 1, 27)


func test_every_outfit_has_occlusion_rules_matching_its_parts() -> void:
	for outfit in _data().outfits:
		assert_true(PORTRAIT.occlusion.has(outfit.id), String(outfit.id))
		assert_eq(PORTRAIT.occlusion.get(outfit.id), ProtagonistPortrait.occlusion_for(outfit.show_parts), String(outfit.id))
	for style in PORTRAIT.trimmed_beards:
		assert_true(PORTRAIT.beards.has(PORTRAIT.trimmed_beards[style]), style)


func test_hood_hides_hair_mask_hides_beard_and_collar_trims_long_beard() -> void:
	var watcher: CostumeData = _outfit(&"story_watcher")
	var noble: CostumeData = _outfit(&"story_noble")
	var plate: CostumeData = _outfit(&"story_plate")
	assert_true(PORTRAIT.hair_texture(watcher, "hair_long") == null)
	assert_true(PORTRAIT.beard_texture(watcher, "beard_full") == null)
	assert_eq(PORTRAIT.beard_texture(noble, "beard_long"), PORTRAIT.beards["beard_full"])
	assert_eq(PORTRAIT.beard_texture(plate, "beard_long"), PORTRAIT.beards["beard_long"])
	assert_true(PORTRAIT.hair_texture(plate, "") == null)
	assert_eq(PORTRAIT.hair_texture(plate, "hair_bun"), PORTRAIT.hair_styles["hair_bun"])


func test_layers_are_slot_coded_for_the_palette_material() -> void:
	var allowed: Dictionary = {"base": [3], "hair": [4], "beard": [4], "outfit": [0, 1, 2, 5, 6]}
	_assert_slots(PORTRAIT.base, allowed["base"], "base")
	for style in PORTRAIT.hair_styles:
		_assert_slots(PORTRAIT.hair_styles[style], allowed["hair"], style)
	for style in PORTRAIT.beards:
		_assert_slots(PORTRAIT.beards[style], allowed["beard"], style)
	for id in PORTRAIT.outfits:
		_assert_slots(PORTRAIT.outfits[id], allowed["outfit"], String(id))


func test_view_follows_the_campaign_look_and_swaps_live() -> void:
	var view: ProtagonistPortraitView = ProtagonistPortraitView.new()
	var campaign: StoryCampaign = StoryCampaign.create("Kael", 0, 0, 0, 0, 1)
	campaign.look = _data().outfits.find(_outfit(&"story_plate"))
	campaign.hair = _data().hair_styles.find("hair_bun")
	campaign.beard = _data().beard_styles.find("beard_long")
	view.show_campaign(campaign)
	var layers: Array[Texture2D] = view.layer_textures()
	assert_eq(layers[0], PORTRAIT.base)
	assert_eq(layers[1], PORTRAIT.beards["beard_long"])
	assert_eq(layers[2], PORTRAIT.outfits[&"story_plate"])
	assert_eq(layers[3], PORTRAIT.hair_styles["hair_bun"])
	campaign.look = _data().outfits.find(_outfit(&"story_watcher"))
	view.show_campaign(campaign)
	layers = view.layer_textures()
	assert_true(layers[1] == null, "mask hides the beard")
	assert_true(layers[3] == null, "hood hides the hair")
	view.free()


func _outfit(id: StringName) -> CostumeData:
	for outfit in _data().outfits:
		if outfit.id == id:
			return outfit
	return null


func _assert_slots(texture: Texture2D, allowed: Array, label: String) -> void:
	var image: Image = texture.get_image()
	assert_eq(image.get_size(), Vector2i(64, 64), label)
	var drawn: int = 0
	for y in image.get_height():
		for x in image.get_width():
			var pixel: Color = image.get_pixel(x, y)
			if pixel.a < 0.5:
				continue
			drawn += 1
			var slot: int = roundi(pixel.g * SLOT_SCALE)
			if not allowed.has(slot):
				assert_true(false, "%s: slot %d at %d,%d" % [label, slot, x, y])
				return
	assert_gt(float(drawn), 0.0, label)
