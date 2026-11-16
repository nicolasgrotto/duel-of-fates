extends TestCase

const EFFECTS: EffectsConfig = preload("res://data/balance/effects_config.tres")
const SKIN_CEILING: float = 0.6


func _rig() -> FighterRig:
	var data: CharacterData = CharacterRoster.character(&"heron")
	var rig: FighterRig = FighterRig.new()
	rig.build(data, data.costumes[0])
	return rig


func test_the_body_caps_the_light_on_skin_and_eyes() -> void:
	assert_almost(EFFECTS.skin_light_ceiling, SKIN_CEILING)
	var rig: FighterRig = _rig()
	assert_eq(rig.shader_material.shader, FighterRig.FACE_LIGHT_SHADER)
	assert_almost(rig.shader_material.get_shader_parameter(&"skin_light_ceiling"), SKIN_CEILING)
	assert_eq(rig.prosthetic_material.shader, FighterRig.FACE_LIGHT_SHADER)
	rig.free()


func test_the_reflection_keeps_the_default_light() -> void:
	var rig: FighterRig = _rig()
	assert_eq(rig.reflection_material.shader, FighterRig.MATERIAL_SHADER)
	assert_eq(rig.reflection_material.get_shader_parameter(&"palette"), rig.shader_material.get_shader_parameter(&"palette"))
	rig.set_flash(0.5)
	assert_almost(rig.reflection_material.get_shader_parameter(&"flash"), 0.5)
	rig.free()

