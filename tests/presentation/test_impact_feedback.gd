extends TestCase

const EFFECTS: EffectsConfig = preload("res://data/balance/effects_config.tres")
const BANK: SoundBank = preload("res://data/audio/sound_bank.tres")
const IMPACT_SOUNDS: Array[StringName] = [&"hit_light", &"hit_heavy", &"block", &"block_heavy", &"clash"]


func _event(type: CombatEvent.Type, heavy: bool) -> CombatEvent:
	var event: CombatEvent = CombatEvent.new()
	event.type = type
	event.heavy = heavy
	return event


func test_block_recipe_follows_the_heavy_flag() -> void:
	var director: EffectsDirector = EffectsDirector.new()
	director.config = EFFECTS
	assert_eq(director.recipe_for(_event(CombatEvent.Type.BLOCK, false)), EFFECTS.block)
	assert_eq(director.recipe_for(_event(CombatEvent.Type.BLOCK, true)), EFFECTS.block_heavy)
	assert_eq(director.recipe_for(_event(CombatEvent.Type.HIT, false)), EFFECTS.hit_light)
	director.free()


func test_heavy_block_sits_between_the_block_and_the_heavy_hit() -> void:
	var block: EffectRecipe = EFFECTS.block
	var heavy_block: EffectRecipe = EFFECTS.block_heavy
	assert_gt(heavy_block.shake, block.shake)
	assert_lt(heavy_block.shake, EFFECTS.hit_heavy.shake)
	assert_lt(heavy_block.rumble_strong, EFFECTS.hit_heavy.rumble_strong)
	assert_eq(heavy_block.flash, 0.0)
	assert_eq(heavy_block.punch_in, 0.0)


func test_light_hit_recipe_gains_no_effect() -> void:
	var light: EffectRecipe = EFFECTS.hit_light
	assert_eq(light.shake, 0.0)
	assert_eq(light.flash, 0.0)
	assert_eq(light.punch_in, 0.0)
	assert_eq(light.rumble_duration, 0.0)


func test_block_sound_follows_the_heavy_flag() -> void:
	assert_eq(DuelAudio.block_sound(_event(CombatEvent.Type.BLOCK, false)), &"block")
	assert_eq(DuelAudio.block_sound(_event(CombatEvent.Type.BLOCK, true)), &"block_heavy")


func test_each_impact_sound_has_three_distinct_files() -> void:
	for id in IMPACT_SOUNDS:
		assert_eq(BANK.variant_count(id), 3, String(id))
		var paths: Dictionary = {}
		for roll in 3:
			var sound: AudioStream = BANK.pick(id, roll)
			assert_true(sound != null, "%s %d" % [id, roll])
			paths[sound.resource_path] = true
		assert_eq(paths.size(), 3, String(id))
		assert_eq(BANK.pick(id, 0), BANK.stream(id))


func test_sounds_without_variants_always_pick_the_same_file() -> void:
	assert_eq(BANK.variant_count(&"parry"), 1)
	for roll in [0, 1, 7, -3]:
		assert_eq(BANK.pick(&"parry", roll), BANK.stream(&"parry"))
