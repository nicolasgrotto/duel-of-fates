extends TestCase

const HOODLESS: Array[StringName] = [&"shadow", &"mirror", &"ember", &"echo", &"sovereign"]


func _rig(data: CharacterData, costume: int) -> FighterRig:
	var rig: FighterRig = FighterRig.new()
	rig.build(data, data.costumes[costume])
	return rig


func test_the_hoodless_costume_uses_its_own_drawn_frames() -> void:
	for id in HOODLESS:
		var data: CharacterData = CharacterRoster.character(id)
		var hoodless: FighterRig = _rig(data, 1)
		assert_ne(hoodless.frame_set, data.art.body_frames, "%s costume 1 has its own frames" % id)
		assert_eq(hoodless.frame_set.resource_path, "res://assets/characters/%s_drawn_c1/body_frames.tres" % id)
		assert_false(hoodless.frame_set.is_painted("hood"), "%s costume 1 paints no hood" % id)
		assert_true(hoodless.get("_drawn") != null, "%s costume 1 shows the drawn body" % id)
		hoodless.free()
		for costume in data.costumes.size():
			if costume == 1:
				continue
			var other: FighterRig = _rig(data, costume)
			assert_eq(other.frame_set, data.art.body_frames, "%s costume %d keeps the default frames" % [id, costume])
			other.free()


func test_costumes_without_their_own_frames_fall_back_to_the_default_set() -> void:
	var data: CharacterData = CharacterRoster.character(&"guardian")
	for costume in data.costumes:
		assert_eq(data.art.frames_for(costume), data.art.body_frames)
	assert_eq(data.art.frames_for(null), data.art.body_frames)
