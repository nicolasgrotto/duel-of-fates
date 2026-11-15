extends TestCase

const EFFECTS: EffectsConfig = preload("res://data/balance/effects_config.tres")
const HILTS: HiltCatalog = preload("res://data/hilts/hilt_catalog.tres")
const EXTRA_IDS: Array[StringName] = [&"awakened_shadow", &"foretold_eclipse", &"holster"]
const MINIMUM_VISIBLE_PIXELS: float = 5.0


func _all_ids() -> Array[StringName]:
	var ids: Array[StringName] = CharacterRoster.IDS.duplicate()
	ids.append_array(EXTRA_IDS)
	return ids


func test_blade_layers_nest_from_core_to_halo() -> void:
	assert_lt(EFFECTS.blade_core_width, EFFECTS.blade_color_width)
	assert_lt(EFFECTS.blade_color_width, EFFECTS.blade_halo_inner_width)
	assert_lt(EFFECTS.blade_halo_inner_width, EFFECTS.blade_halo_outer_width)
	assert_lt(EFFECTS.blade_halo_outer_width, EFFECTS.blade_halo_wide_width)
	assert_gt(EFFECTS.blade_halo_inner_alpha, EFFECTS.blade_halo_outer_alpha)
	assert_gt(EFFECTS.blade_halo_outer_alpha, EFFECTS.blade_halo_wide_alpha)


func test_every_blade_shows_at_least_five_grid_pixels() -> void:
	for id in _all_ids():
		var weapon: WeaponData = load(CharacterRoster.path(id)).weapon
		var pixels: float = BladeView.layer_pixels(EFFECTS.blade_halo_inner_width * maxf(weapon.blade_width, BladeView.THINNEST), EFFECTS.units_per_pixel)
		assert_true(pixels >= MINIMUM_VISIBLE_PIXELS, "%s shows %.0f pixels" % [id, pixels])


func test_layer_widths_are_odd_pixel_counts() -> void:
	for units in [3.0, 6.0, 10.0, 14.0, 22.0]:
		var pixels: int = int(BladeView.layer_pixels(units, EFFECTS.units_per_pixel))
		assert_eq(pixels % 2, 1, "%.0f u" % units)


func test_every_layer_is_odd_and_shows_a_pixel_on_each_side() -> void:
	for id in _all_ids():
		var weapon: WeaponData = load(CharacterRoster.path(id)).weapon
		var thickness: float = maxf(weapon.blade_width, BladeView.THINNEST)
		for boost in [1.0, 1.0 + BladeView.FLARE_GROWTH]:
			var outer: float = INF
			for layer in BladeView.Layer.values():
				var pixels: float = BladeView.stacked_pixels(EFFECTS, thickness, boost, layer)
				assert_eq(int(pixels) % 2, 1, "%s layer %d is odd" % [id, layer])
				assert_eq(pixels, floorf(pixels), "%s layer %d is whole" % [id, layer])
				assert_true(pixels <= outer - BladeView.LAYER_STEP, "%s layer %d nests" % [id, layer])
				outer = pixels


func test_core_follows_the_same_pixel_rule() -> void:
	assert_eq(BladeView.stacked_pixels(EFFECTS, 1.0, 1.0, BladeView.Layer.CORE), 3.0)
	assert_eq(BladeView.stacked_pixels(EFFECTS, 0.75, 1.0, BladeView.Layer.CORE), 1.0, "the wasp keeps its color band")
	assert_eq(BladeView.stacked_pixels(EFFECTS, 1.8, 1.0, BladeView.Layer.CORE), 5.0)


func test_blade_widths_keep_the_order_of_the_weapons() -> void:
	var widths: Dictionary = {}
	for id in [&"wasp", &"guardian", &"bastion", &"forge"]:
		var weapon: WeaponData = load(CharacterRoster.path(id)).weapon
		widths[id] = BladeView.stacked_pixels(EFFECTS, maxf(weapon.blade_width, BladeView.THINNEST), 1.0, BladeView.Layer.INNER)
	assert_lt(widths[&"wasp"], widths[&"guardian"])
	assert_lt(widths[&"guardian"], widths[&"bastion"])
	assert_lt(widths[&"bastion"], widths[&"forge"])


func test_flicker_breathes_and_reduced_effects_stops_it() -> void:
	var blade: BladeView = BladeView.new()
	var seen: Dictionary = {}
	for step in 40:
		blade.advance_flicker(0.031)
		seen[snappedf(blade.flicker, 0.001)] = true
	assert_gt(float(seen.size()), 5.0, "the halo keeps breathing")
	assert_true(blade.flicker <= 1.0 + EFFECTS.blade_flicker_amount + 0.001)
	assert_true(blade.flicker >= 1.0 - EFFECTS.blade_flicker_amount - 0.001)
	blade.reduced = true
	blade.advance_flicker(0.031)
	assert_eq(blade.flicker, 1.0)
	assert_eq(blade.light_flicker(), 1.0)
	assert_lt(blade.halo_scale(), 1.0, "reduced effects dim the halo")
	blade.free()


func test_trail_ends_in_bands() -> void:
	var seen: Dictionary = {}
	for step in 100:
		seen[BladeTrail.band_alpha(step / 100.0, EFFECTS)] = true
	assert_eq(seen.size(), 3, "three hard bands")
	assert_gt(BladeTrail.band_alpha(0.0, EFFECTS), BladeTrail.band_alpha(0.5, EFFECTS))
	assert_gt(BladeTrail.band_alpha(0.5, EFFECTS), BladeTrail.band_alpha(0.99, EFFECTS))
	assert_lt(BladeTrail.band_base(0.0, EFFECTS), BladeTrail.band_base(0.99, EFFECTS), "older bands retreat toward the tip")


func test_second_lights_respect_the_scene_limit() -> void:
	assert_eq(FighterView.second_light_grants([true, true], 4), [true, true] as Array[bool])
	assert_eq(FighterView.second_light_grants([true, true], 3), [true, false] as Array[bool])
	assert_eq(FighterView.second_light_grants([true, true], 2), [false, false] as Array[bool])
	assert_eq(FighterView.second_light_grants([false, true], 3), [false, true] as Array[bool])


func test_spark_force_follows_the_contact() -> void:
	var event: CombatEvent = CombatEvent.new()
	event.type = CombatEvent.Type.CLASH
	event.heavy = false
	var light: float = EffectsDirector.contact_force(event, EFFECTS)
	event.heavy = true
	var heavy: float = EffectsDirector.contact_force(event, EFFECTS)
	event.type = CombatEvent.Type.TECHNIQUE_CLASH
	var technique: float = EffectsDirector.contact_force(event, EFFECTS)
	assert_lt(light, 1.0)
	assert_gt(heavy, 1.0)
	assert_gt(technique, heavy)
	event.type = CombatEvent.Type.SHOVE
	assert_eq(EffectsDirector.contact_force(event, EFFECTS), 1.0, "only blade contacts scale")


func test_every_fighter_has_a_unique_hilt() -> void:
	var seen: Dictionary = {}
	for id in _all_ids():
		var design: HiltDesign = HILTS.design_for(id)
		assert_true(design != null, "%s has a hilt" % id)
		if design == null:
			continue
		assert_false(seen.has(design.signature()), "%s repeats the hilt of %s" % [id, seen.get(design.signature(), "")])
		seen[design.signature()] = id


func test_frame_stats_report_the_window() -> void:
	var stats: FrameStats = FrameStats.new()
	for step in 99:
		stats.add(10.0)
	stats.add(40.0)
	stats.refresh()
	assert_eq(stats.frames, 100)
	assert_eq(stats.spikes, 1)
	assert_eq(stats.typical_ms, 10.0)
	assert_eq(stats.worst_ms, 40.0)
	assert_eq(stats.low_ms, 40.0)
	stats.reset()
	assert_eq(stats.frames, 0)
	assert_eq(stats.worst_ms, 0.0)


func test_a_painted_eclipse_glyph_keeps_only_the_halo() -> void:
	var blade: BladeView = BladeView.new()
	blade.eyes_visible = true
	assert_true(blade.draws_eye_core(), "the anchored circle draws the eye while the frame has no glyph")
	assert_true(blade.draws_eye_halo())
	blade.eyes_painted = true
	assert_false(blade.draws_eye_core(), "a painted glyph replaces the circle core")
	assert_true(blade.draws_eye_halo(), "the halo stays around the painted glyph")
	blade.eyes_halo = false
	assert_false(blade.draws_eye_halo())
	blade.eyes_visible = false
	blade.eyes_painted = false
	assert_false(blade.draws_eye_core())
	blade.free()


func test_the_rig_reads_the_glyph_from_the_current_frame() -> void:
	var data: CharacterData = CharacterRoster.character(&"shadow")
	var rig: FighterRig = FighterRig.new()
	rig.build(data, data.costumes[0])
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, data, DuelFixture.CONFIG)
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	var pose: RigPose = RigPose.new()
	solver.solve(fighter, fighter, pose)
	rig.apply(pose, 1, 0.0)
	assert_true(rig.drawn_body_shown())
	var frame: BodyFrame = rig._drawn.frame_set.frames[rig._drawn.current]
	var stored: bool = frame.eye_glyph
	assert_eq(rig.paints_eye_glyph(), stored)
	frame.eye_glyph = not stored
	assert_eq(rig.paints_eye_glyph(), not stored)
	frame.eye_glyph = stored
	rig.free()
