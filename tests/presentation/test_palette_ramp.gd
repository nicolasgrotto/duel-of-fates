extends TestCase

const EXTRA_IDS: Array[StringName] = [&"awakened_shadow", &"holster", &"foretold_eclipse"]
const SAMPLES: int = 32


func _ids() -> Array[StringName]:
	var ids: Array[StringName] = CharacterRoster.IDS.duplicate()
	ids.append_array(EXTRA_IDS)
	return ids


func _encoded(red: float, slot: int) -> ImageTexture:
	var image: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	image.set_pixel(0, 0, Color8(roundi(red * 255.0), roundi(slot / PaletteBake.SLOT_SCALE * 255.0), 0, 255))
	return ImageTexture.create_from_image(image)


func _baked(red: float, slot: int, colors: PackedColorArray, ramp: PackedColorArray) -> Color:
	return PaletteBake.texture(_encoded(red, slot), colors, ramp).get_image().get_pixel(0, 0)


func test_a_costume_without_ramp_keeps_the_scalar_shade() -> void:
	var colors: PackedColorArray = CostumeData.DEFAULT_COLORS
	var empty: PackedColorArray = PackedColorArray()
	var knots: PackedColorArray = PaletteRamp.knots(colors, empty)
	for slot in PaletteRamp.SLOTS:
		for step in SAMPLES:
			var red: float = step / float(SAMPLES - 1)
			var shaded: Color = PaletteRamp.shade(colors, knots, PaletteRamp.mask(empty), slot, red)
			var scalar: Color = colors[slot] * red * PaletteRamp.LIGHT_SCALE
			assert_almost(shaded.r, scalar.r)
			assert_almost(shaded.g, scalar.g)
			assert_almost(shaded.b, scalar.b)


func test_every_costume_carries_a_valid_ramp() -> void:
	for id in _ids():
		var data: CharacterData = CharacterRoster.character(id)
		for costume in data.costumes:
			assert_true(PaletteRamp.valid(costume.ramp), "%s/%s has a ramp" % [id, costume.id])
			assert_eq(PaletteRamp.mask(costume.ramp) & (1 << CostumeData.Slot.EYES), 0, "%s eyes keep the scalar path" % id)


func test_the_bake_and_the_ramp_meet_at_every_knot() -> void:
	for id in _ids():
		var costume: CostumeData = CharacterRoster.character(id).costumes[0]
		var knots: PackedColorArray = PaletteRamp.knots(costume.colors, costume.ramp)
		var bits: int = PaletteRamp.mask(costume.ramp)
		for slot in PaletteRamp.SLOTS:
			if (bits & (1 << slot)) == 0:
				continue
			for knot in PaletteRamp.KNOTS:
				var target: Color = knots[slot * PaletteRamp.KNOTS + knot]
				var red: float = target.a
				var shaded: Color = PaletteRamp.shade(costume.colors, knots, bits, slot, red)
				var baked: Color = _baked(red, slot, costume.colors, costume.ramp)
				assert_true(absf(shaded.r - target.r) < 0.002 and absf(shaded.g - target.g) < 0.002 and absf(shaded.b - target.b) < 0.002, "%s slot %d knot %d" % [id, slot, knot])
				assert_true(absf(baked.r - minf(shaded.r, 1.0)) < 0.01 and absf(baked.g - minf(shaded.g, 1.0)) < 0.01 and absf(baked.b - minf(shaded.b, 1.0)) < 0.01, "%s bake slot %d knot %d" % [id, slot, knot])


func test_the_ramp_keeps_the_base_tone_of_the_costume() -> void:
	for id in _ids():
		for costume in CharacterRoster.character(id).costumes:
			var knots: PackedColorArray = PaletteRamp.knots(costume.colors, costume.ramp)
			var bits: int = PaletteRamp.mask(costume.ramp)
			for slot in PaletteRamp.SLOTS:
				if (bits & (1 << slot)) == 0:
					continue
				var base: Color = costume.colors[slot]
				var found: bool = false
				for knot in PaletteRamp.KNOTS:
					var value: Color = knots[slot * PaletteRamp.KNOTS + knot]
					found = found or (absf(value.r - base.r) < 0.002 and absf(value.g - base.g) < 0.002 and absf(value.b - base.b) < 0.002)
				assert_true(found, "%s/%s slot %d keeps the base tone as a knot" % [id, costume.id, slot])
