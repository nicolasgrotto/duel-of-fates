extends TestCase

const Sets = preload("res://tools/inspect/capture/sets.gd")
const Layers = preload("res://tools/inspect/capture/layers.gd")
const DuelScreenScript = preload("res://screens/duel/duel_screen.gd")
const EFFECTS: EffectsConfig = preload("res://data/balance/effects_config.tres")
const SUBJECTS: String = "P18"
const TICK: float = 1.0 / 60.0
const SETTLE_TICKS: int = 4
const SLOT_STEPS: float = 7.0
const SLOT_TOLERANCE: float = 0.02
const SKIN_SLOT: int = 3
const METAL_SLOT: int = 5
const EYE_SLOT: int = 7
const METAL_SKIN_NEIGHBORS: int = 2
const SCALE_TOLERANCE: float = 0.001
const BODY_LAYER_GROUPS: PackedStringArray = ["frame", "arm", "hand", "cloth", "piece"]
const AFTERIMAGE_MAX_ALPHA: float = 0.35
const AFTERIMAGE_LIFE: float = 0.22

const KNOWN_OUTSIDE: Dictionary = {
	"guardian/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"guardian/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"elder/1": {"origin": "K2", "pieces": ["cloth:cape", "head:hood"]},
	"foretold/1": {"origin": "K2", "pieces": ["cloth:cape", "head:hood"]},
	"foretold/2": {"origin": "K2", "pieces": ["cloth:cape", "head:hood", "head:mask", "shoulder_back:pad", "shoulder_front:pad"]},
	"foretold/3": {"origin": "K2", "pieces": ["chest:collar"]},
	"foretold/4": {"origin": "K2", "pieces": ["cloth:cape", "head:mask"]},
	"holster/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"holster/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"shadow/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"shadow/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"mirror/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"ember/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"echo/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"sovereign/1": {"origin": "K2", "pieces": ["head:mask"]},
	"bastion/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"forge/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"forge/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"mirror/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"lance/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"lance/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"echo/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"ember/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"heron/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"heron/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"wasp/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"wasp/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"reaper/1": {"origin": "K2", "pieces": ["cloth:cape", "head:hood"]},
	"reaper/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"corsair/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"corsair/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
	"lynx/1": {"origin": "K2", "pieces": ["chest:collar", "chest:neckerchief"]},
	"lynx/2": {"origin": "K2", "pieces": ["shoulder_back:pad", "shoulder_front:pad"]},
}
const KNOWN_NET_SCALE: Dictionary = {}
const KNOWN_METAL_BY_SKIN: Dictionary = {
	"elder": {"origin": "A4", "frames": ["attack_1", "attack_2", "attack_3", "defense", "dodge_1", "dodge_2", "guard", "hit", "pushed", "walk_1", "walk_2", "walk_3", "walk_4"]},
	"foretold": {"origin": "A4", "frames": ["attack_1", "attack_2", "defense", "guard", "pushed", "walk_2", "walk_3"]},
	"shadow": {"origin": "A4", "frames": ["attack_1", "attack_2", "defense", "dodge_1", "dodge_2", "guard"]},
	"awakened_shadow": {"origin": "A4", "frames": ["attack_1", "hit", "walk_2"]},
	"bastion": {"origin": "A4", "frames": ["attack_2", "attack_3", "dodge_1", "dodge_2", "guard", "walk_1", "walk_3"]},
	"mirror": {"origin": "A4", "frames": ["walk_3"]},
	"sovereign": {"origin": "A4", "frames": ["attack_3", "defense", "guard", "hit", "walk_3", "walk_4"]},
	"lance": {"origin": "A4", "frames": ["hit"]},
	"echo": {"origin": "A4", "frames": ["attack_1", "attack_2", "dodge_1", "dodge_2", "hit", "walk_3", "walk_4"]},
	"heron": {"origin": "A4", "frames": ["attack_2"]},
	"reaper": {"origin": "A4", "frames": ["defense", "dodge_1", "dodge_2"]},
	"lynx": {"origin": "A4", "frames": ["attack_1", "attack_2", "hit", "walk_4"]},
}
const DARK_EYE_RED_MAX: int = 13
const KNOWN_DULL_EYES: Dictionary = {
	"reaper": {"origin": "A13", "texels": 5},
}
const KNOWN_REFLECTION_ORDER: Dictionary = {
	"bastion": {"origin": "09: tie of z_index in the reflection", "inverted": ["hand_front:hand>hand_back:hand"]},
	"corsair": {"origin": "09: tie of z_index in the reflection", "inverted": ["hand_front:hand>hand_back:hand"]},
	"elder": {"origin": "09: tie of z_index in the reflection", "inverted": ["hand_front:hand>hand_back:hand"]},
	"foretold": {"origin": "09: tie of z_index in the reflection", "inverted": ["hand_front:hand>hand_back:hand"]},
	"forge": {"origin": "09: tie of z_index in the reflection", "inverted": ["hand_front:hand>hand_back:hand"]},
	"guardian": {"origin": "09: tie of z_index in the reflection", "inverted": ["hand_front:hand>hand_back:hand"]},
	"holster": {"origin": "09: tie of z_index in the reflection", "inverted": ["hand_front:hand>hand_back:hand"]},
	"lance": {"origin": "09: tie of z_index in the reflection", "inverted": ["hand_front:hand>hand_back:hand"]},
}


func _subjects() -> PackedStringArray:
	return Sets.expand(PackedStringArray([SUBJECTS]))


func _guard_pose(data: CharacterData) -> RigPose:
	var fighter: FighterState = FighterState.new()
	fighter.setup(0, data, DuelFixture.CONFIG)
	var rival: FighterState = FighterState.new()
	rival.setup(1, DuelFixture.SHADOW, DuelFixture.CONFIG)
	var solver: PoseSolver = PoseSolver.new()
	solver.setup(data, data.art)
	var pose: RigPose = RigPose.new()
	solver.solve(fighter, rival, pose)
	return pose


func _rig_in_guard(data: CharacterData, costume: CostumeData) -> FighterRig:
	var rig: FighterRig = FighterRig.new()
	rig.build(data, costume)
	rig.body_category = &"guard"
	var pose: RigPose = _guard_pose(data)
	for tick in SETTLE_TICKS:
		rig.apply(pose, 1, TICK)
	return rig


func _outside_pieces(rig: FighterRig) -> PackedStringArray:
	var names: PackedStringArray = []
	for item: Dictionary in Layers.rig_items(rig):
		if not Layers.allowed(item["item"], item["group"]):
			names.append(item["name"])
	names.sort()
	return names


func _catalogued(table: Dictionary, key: String, field: String, fallback: Variant) -> Variant:
	return (table[key] as Dictionary)[field] if table.has(key) else fallback


func _stale(table: Dictionary, seen: Dictionary, check: String) -> void:
	for key: String in table:
		if not seen.has(key):
			_fail("%s: exception %s (%s) no longer occurs, remove it" % [check, key, table[key]["origin"]])


func test_only_allowed_pieces_show_over_the_frame() -> void:
	var seen: Dictionary = {}
	for id in _subjects():
		var data: CharacterData = CharacterRoster.character(StringName(id))
		for index in data.costumes.size():
			var rig: FighterRig = _rig_in_guard(data, data.costumes[index])
			var key: String = "%s/%d" % [id, index]
			if rig.drawn_body_shown():
				var outside: PackedStringArray = _outside_pieces(rig)
				if not outside.is_empty():
					seen[key] = true
				assert_eq(outside, PackedStringArray(_catalogued(KNOWN_OUTSIDE, key, "pieces", [])), "outside %s" % key)
			rig.free()
	_stale(KNOWN_OUTSIDE, seen, "outside")


func _net_scale(rig: FighterRig) -> Vector2:
	return (rig.get_transform() * rig._drawn.get_transform()).get_scale() / EFFECTS.units_per_pixel


func test_frame_texel_lands_on_one_grid_pixel() -> void:
	var seen: Dictionary = {}
	for id in _subjects():
		var data: CharacterData = CharacterRoster.character(StringName(id))
		var rig: FighterRig = _rig_in_guard(data, data.costumes[0])
		assert_true(rig._drawn != null, "%s has a drawn body" % id)
		if rig._drawn != null:
			var net: Vector2 = _net_scale(rig)
			assert_almost(net.x, net.y, SCALE_TOLERANCE, "%s scales the frame evenly" % id)
			var expected: float = _catalogued(KNOWN_NET_SCALE, id, "scale", 1.0)
			if absf(net.y - 1.0) > SCALE_TOLERANCE:
				seen[id] = true
			assert_almost(snappedf(net.y, SCALE_TOLERANCE), expected, SCALE_TOLERANCE, "net scale %s %.3f" % [id, net.y])
		rig.free()
	_stale(KNOWN_NET_SCALE, seen, "net scale")


func _texel_slots(image: Image) -> PackedInt32Array:
	var slots: PackedInt32Array = []
	slots.resize(image.get_width() * image.get_height())
	var data: PackedByteArray = image.get_data()
	for index in slots.size():
		slots[index] = -1 if data[index * 4 + 3] == 0 else roundi(data[index * 4 + 1] / 255.0 * SLOT_STEPS)
	return slots


func _skin_neighbors(slots: PackedInt32Array, width: int, height: int, x: int, y: int) -> int:
	var count: int = 0
	for dy in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			var nx: int = x + dx
			var ny: int = y + dy
			if (dx != 0 or dy != 0) and nx >= 0 and ny >= 0 and nx < width and ny < height and slots[ny * width + nx] == SKIN_SLOT:
				count += 1
	return count


func _texture_counts(texture: Texture2D) -> Dictionary:
	var image: Image = texture.get_image()
	image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	var width: int = image.get_width()
	var height: int = image.get_height()
	var data: PackedByteArray = image.get_data()
	var slots: PackedInt32Array = _texel_slots(image)
	var counts: Dictionary = {"loose_slot": 0, "partial_alpha": 0, "metal_by_skin": 0, "dull_eye": 0, "light_eye": 0, "stray_emission": 0}
	for y in height:
		for x in width:
			var index: int = y * width + x
			if slots[index] < 0:
				continue
			var slot: float = data[index * 4 + 1] / 255.0 * SLOT_STEPS
			if absf(slot - roundf(slot)) > SLOT_TOLERANCE:
				counts["loose_slot"] += 1
			if data[index * 4 + 3] != 255:
				counts["partial_alpha"] += 1
			var emissive: bool = data[index * 4 + 2] > 0
			if slots[index] == EYE_SLOT and not emissive:
				counts["dull_eye"] += 1
				if data[index * 4] > DARK_EYE_RED_MAX:
					counts["light_eye"] += 1
			if slots[index] != EYE_SLOT and emissive:
				counts["stray_emission"] += 1
			if slots[index] == METAL_SLOT and _skin_neighbors(slots, width, height, x, y) >= METAL_SKIN_NEIGHBORS:
				counts["metal_by_skin"] += 1
	return counts


func test_frame_textures_keep_slots_metal_and_eyes() -> void:
	var seen_metal: Dictionary = {}
	var seen_eyes: Dictionary = {}
	for id in _subjects():
		var frames: BodyFrameSet = CharacterRoster.character(StringName(id)).art.body_frames
		var metal_frames: PackedStringArray = []
		var dull_eyes: int = 0
		var eclipse: bool = CharacterRoster.character(StringName(id)).eclipse_eyes
		for frame in frames.frames:
			var counts: Dictionary = _texture_counts(frame.texture)
			assert_eq(counts["loose_slot"], 0, "%s/%s stores whole slots in G" % [id, frame.id])
			assert_eq(counts["partial_alpha"], 0, "%s/%s has no partial alpha" % [id, frame.id])
			assert_eq(counts["stray_emission"], 0, "%s/%s emits only in the eye slot" % [id, frame.id])
			if counts["metal_by_skin"] > 0:
				metal_frames.append(String(frame.id))
			if eclipse:
				dull_eyes += counts["dull_eye"]
			else:
				assert_eq(counts["light_eye"], 0, "%s/%s keeps the eye dark outside the eclipse" % [id, frame.id])
		metal_frames.sort()
		if not metal_frames.is_empty():
			seen_metal[id] = true
		if dull_eyes > 0:
			seen_eyes[id] = true
		assert_eq(metal_frames, PackedStringArray(_catalogued(KNOWN_METAL_BY_SKIN, id, "frames", [])), "metal by skin %s" % id)
		assert_eq(dull_eyes, _catalogued(KNOWN_DULL_EYES, id, "texels", 0), "dull eye texels %s" % id)
	_stale(KNOWN_METAL_BY_SKIN, seen_metal, "metal by skin")
	_stale(KNOWN_DULL_EYES, seen_eyes, "dull eyes")


func _draw_order(rig: FighterRig) -> PackedStringArray:
	var items: Array[Dictionary] = []
	for item: Dictionary in Layers.rig_items(rig):
		if BODY_LAYER_GROUPS.has(item["group"]) and (item["item"] is Sprite2D or item["item"] is ClothStrip):
			item["order"] = items.size()
			items.append(item)
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var za: int = (a["item"] as CanvasItem).z_index
		var zb: int = (b["item"] as CanvasItem).z_index
		return za < zb if za != zb else a["order"] < b["order"])
	var names: PackedStringArray = []
	for item in items:
		names.append(item["name"])
	return names


func _reflection_order(rig: FighterRig) -> PackedStringArray:
	if rig._layers.is_empty():
		rig._build_layers()
	var names: Dictionary = {}
	for item: Dictionary in Layers.rig_items(rig):
		names[item["item"]] = item["name"]
	var order: PackedStringArray = []
	for node in rig._layers:
		if Layers.shown(node):
			order.append(names.get(node, String(node.name)))
	return order


func _inversions(drawn: PackedStringArray, reflected: PackedStringArray) -> PackedStringArray:
	var pairs: PackedStringArray = []
	for i in drawn.size():
		for j in range(i + 1, drawn.size()):
			if reflected.find(drawn[i]) > reflected.find(drawn[j]):
				pairs.append("%s>%s" % [drawn[i], drawn[j]])
	return pairs


func test_reflection_draws_the_visible_body_in_draw_order() -> void:
	var seen: Dictionary = {}
	for id in _subjects():
		var data: CharacterData = CharacterRoster.character(StringName(id))
		var rig: FighterRig = _rig_in_guard(data, data.costumes[0])
		var reflected: PackedStringArray = _reflection_order(rig)
		var drawn: PackedStringArray = _draw_order(rig)
		var sorted_reflected: PackedStringArray = reflected.duplicate()
		var sorted_drawn: PackedStringArray = drawn.duplicate()
		sorted_reflected.sort()
		sorted_drawn.sort()
		assert_eq(sorted_reflected, sorted_drawn, "%s reflection draws the same visible body" % id)
		var inverted: PackedStringArray = _inversions(drawn, reflected)
		if not inverted.is_empty():
			seen[id] = true
		assert_eq(inverted, PackedStringArray(_catalogued(KNOWN_REFLECTION_ORDER, id, "inverted", [])), "reflection order %s" % id)
		assert_lt(DuelScreenScript.REFLECTION_DEPTH, FighterRig.BODY_DEPTH + _lowest_depth(rig), "%s reflection stays under the fighter" % id)
		rig.free()
	_stale(KNOWN_REFLECTION_ORDER, seen, "reflection order")


func _lowest_depth(rig: FighterRig) -> int:
	var lowest: int = 0
	for item: Dictionary in Layers.rig_items(rig):
		lowest = mini(lowest, (item["item"] as CanvasItem).z_index)
	return lowest


func _afterimage_sources(rig: FighterRig) -> Array[CanvasItem]:
	var sources: Array[CanvasItem] = []
	for key in rig._sprites:
		if Layers.shown(rig._sprites[key]):
			sources.append(rig._sprites[key])
	if Layers.shown(rig._drawn):
		sources.append(rig._drawn)
	return sources


func test_afterimages_copy_only_the_shown_representation() -> void:
	assert_true(Afterimages.ALPHA <= AFTERIMAGE_MAX_ALPHA, "afterimages stay faint")
	assert_almost(Afterimages.LIFE, AFTERIMAGE_LIFE, 0.0001, "afterimages fade in 0.22 s")
	for id in _subjects():
		var data: CharacterData = CharacterRoster.character(StringName(id))
		var rig: FighterRig = _rig_in_guard(data, data.costumes[0])
		if rig.drawn_body_shown():
			var known: Array = _catalogued(KNOWN_OUTSIDE, "%s/0" % id, "pieces", [])
			var copied: PackedStringArray = []
			for item: Dictionary in Layers.rig_items(rig):
				if _afterimage_sources(rig).has(item["item"]) and not Layers.ALLOWED_GROUPS.has(item["group"]) and not known.has(item["name"]):
					copied.append(item["name"])
			assert_eq(copied, PackedStringArray(), "%s afterimage copies only the frame, the allowed pieces and the catalogued ones" % id)
			assert_true(_afterimage_sources(rig).has(rig._drawn), "%s afterimage copies the frame" % id)
		rig.free()


func test_the_eclipse_circle_sits_on_the_eye_anchor_of_the_shown_frame() -> void:
	for id in [&"shadow", &"ember", &"reaper", &"sovereign", &"awakened_shadow"]:
		var data: CharacterData = CharacterRoster.character(id)
		assert_true(data.eclipse_eyes, String(id))
		var rig: FighterRig = _rig_in_guard(data, data.costumes[0])
		assert_true(rig.drawn_body_shown(), String(id))
		var frame: BodyFrame = rig._drawn.frame_set.frames[rig._drawn.current]
		var anchor: Vector2 = rig._drawn.position + (frame.eye - frame.pivot) * rig._drawn.frame_texel()
		assert_true(rig.eye_position().distance_to(anchor) <= 0.5, "%s circle on the eye anchor" % id)
		assert_eq(rig.shows_eyes(), frame.eye_visible, "%s shows the circle only where the frame shows the eye" % id)
		rig.free()
	var masked: FighterRig = _rig_in_guard(CharacterRoster.character(&"awakened_shadow"), CharacterRoster.character(&"awakened_shadow").costumes[0])
	assert_false(masked.shows_eyes(), "no effect over the painted mask")
	masked.free()
	assert_false(CharacterRoster.character(&"sovereign").art.eye_halo, "the sovereign keeps only the slit")
	assert_true(CharacterRoster.character(&"shadow").art.eye_halo)


func test_the_arms_start_on_the_painted_shoulders_of_the_shown_frame() -> void:
	for id in _subjects():
		var data: CharacterData = CharacterRoster.character(StringName(id))
		var rig: FighterRig = _rig_in_guard(data, data.costumes[0])
		if rig.drawn_body_shown():
			for side in ["front", "back"]:
				var root: Vector2 = (rig._bones["upper_arm_" + side] as Node2D).position
				var anchor: Vector2 = rig._drawn.anchor(StringName("shoulder_" + side))
				assert_true(root.distance_to(anchor) * absf(rig.scale.x) <= 1.0, "%s %s arm root on the shoulder anchor" % [id, side])
		rig.free()
