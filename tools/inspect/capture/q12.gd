extends RefCounted

const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const Layers := preload("res://tools/inspect/capture/layers.gd")
const Leftovers := preload("res://tools/inspect/capture/leftovers.gd")
const Blade := preload("res://tools/inspect/capture/blade.gd")
const SEQUENCE_TICKS: int = 90
const GUARD_DISTANCE: float = 90.0
const POSES: PackedStringArray = ["guard", "attack_1", "attack_2", "attack_3", "defense", "hit", "walk_1", "walk_2", "walk_3", "walk_4", "dodge_1", "dodge_2"]
const SEQUENCES: Array[Dictionary] = [
	{"category": "attack", "distance": 70.0},
	{"category": "defense", "distance": 90.0},
	{"category": "hit", "distance": 60.0},
	{"category": "walk", "distance": 380.0},
	{"category": "dodge", "distance": 120.0},
]
const SPREAD_COUNT: Dictionary = {"defense": 1, "dodge": 2}


func capture(stage: Stage, hero_id: StringName, folder: String, relative: String) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	await stage.open(hero_id, GUARD_DISTANCE)
	entries.append(await _save(stage, "guard", folder, relative))
	await stage.close()
	for sequence in SEQUENCES:
		var rows: Array[Dictionary] = await _play(stage, hero_id, sequence, {}, folder, relative, entries)
		var picks: Dictionary = _pick(sequence["category"], rows)
		if not picks.is_empty():
			await _play(stage, hero_id, sequence, picks, folder, relative, entries)
		var picked: PackedStringArray = []
		for names: PackedStringArray in picks.values():
			picked.append_array(names)
		for name: String in _expected(sequence["category"]):
			if not picked.has(name):
				entries.append({"pose": name, "missing": true})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return POSES.find(a["pose"]) < POSES.find(b["pose"]))
	return entries


func _play(stage: Stage, hero_id: StringName, sequence: Dictionary, picks: Dictionary, folder: String, relative: String, entries: Array[Dictionary]) -> Array[Dictionary]:
	var category: String = sequence["category"]
	var rows: Array[Dictionary] = []
	await stage.open(hero_id, sequence["distance"])
	_start(stage, category)
	var last: int = -1
	for tick in picks:
		last = maxi(last, tick)
	for tick in SEQUENCE_TICKS:
		if not picks.is_empty() and tick > last:
			break
		await stage.tick()
		if picks.has(tick):
			for name: String in picks[tick]:
				entries.append(await _save(stage, name, folder, relative))
		elif picks.is_empty() and _matches(stage.subject(), category):
			rows.append(_row(stage, tick))
	await stage.close()
	return rows


func _start(stage: Stage, category: String) -> void:
	match category:
		"attack":
			stage.hero.command = Intent.Command.LIGHT
		"defense":
			stage.hero.held = Intent.Command.BLOCK
			stage.rival.command = Intent.Command.HEAVY
		"hit":
			stage.rival.command = Intent.Command.HEAVY
		"walk":
			stage.hero.move_x = 1
		"dodge":
			stage.hero.command = Intent.Command.DODGE


func _matches(fighter: FighterState, category: String) -> bool:
	match category:
		"attack":
			return fighter.move != null and fighter.move_phase != FighterState.Phase.NONE
		"defense":
			return fighter.state == FighterState.State.BLOCKING
		"hit":
			return fighter.state == FighterState.State.HIT or fighter.state == FighterState.State.STAGGERED
		"walk":
			return fighter.state == FighterState.State.WALKING
		"dodge":
			return fighter.state == FighterState.State.DODGING
	return false


func _row(stage: Stage, tick: int) -> Dictionary:
	var rig: FighterRig = stage.subject_view().rig
	var facing: float = signf(rig.global_transform.x.x)
	var bones: Dictionary = rig._bones
	return {
		"tick": tick,
		"phase": FighterState.Phase.keys()[stage.subject().move_phase],
		"recoil": (bones["torso"] as Bone2D).global_rotation * facing,
		"stride": (bones["thigh_front"] as Bone2D).global_rotation - (bones["thigh_back"] as Bone2D).global_rotation,
	}


func _expected(category: String) -> PackedStringArray:
	match category:
		"attack":
			return ["attack_1", "attack_2", "attack_3"]
		"walk":
			return ["walk_1", "walk_2", "walk_3", "walk_4"]
		"dodge":
			return ["dodge_1", "dodge_2"]
	return [category]


func _pick(category: String, rows: Array[Dictionary]) -> Dictionary:
	var picks: Dictionary = {}
	if rows.is_empty():
		return picks
	var chosen: Array[Dictionary] = []
	match category:
		"attack":
			chosen = _attack_rows(rows)
		"walk":
			chosen = _walk_rows(rows)
		"hit":
			chosen.append(_least(rows, "recoil"))
		_:
			chosen = _spread(rows, SPREAD_COUNT[category])
	var names: PackedStringArray = _expected(category)
	for i in chosen.size():
		var tick: int = chosen[i]["tick"]
		var listed: PackedStringArray = picks.get(tick, PackedStringArray())
		listed.append(names[i])
		picks[tick] = listed
	return picks


func _attack_rows(rows: Array[Dictionary]) -> Array[Dictionary]:
	var chosen: Array[Dictionary] = []
	for phase in ["STARTUP", "ACTIVE", "RECOVERY"]:
		var group: Array = rows.filter(func(row: Dictionary) -> bool: return row["phase"] == phase)
		if not group.is_empty():
			chosen.append(group[0] if phase == "ACTIVE" else group[group.size() / 2])
	return chosen


func _walk_rows(rows: Array[Dictionary]) -> Array[Dictionary]:
	var settled: Array[int] = []
	for i in range(rows.size() / 3, rows.size()):
		settled.append(i)
	var widest: int = settled[0]
	var narrowest: int = settled[0]
	for i in settled:
		if rows[i]["stride"] > rows[widest]["stride"]:
			widest = i
		if rows[i]["stride"] < rows[narrowest]["stride"]:
			narrowest = i
	var first: int = mini(widest, narrowest)
	var second: int = maxi(widest, narrowest)
	var indices: Array[int] = [first, (first + second) / 2, second, mini(second + (second - first) / 2, rows.size() - 1)]
	var chosen: Array[Dictionary] = []
	for i in indices:
		chosen.append(rows[i])
	return chosen


func _least(rows: Array[Dictionary], key: String) -> Dictionary:
	var best: Dictionary = rows[0]
	for row in rows:
		if row[key] < best[key]:
			best = row
	return best


func _spread(rows: Array[Dictionary], count: int) -> Array[Dictionary]:
	var chosen: Array[Dictionary] = []
	for i in count:
		chosen.append(rows[_half_even((rows.size() - 1) * (i + 1.0) / (count + 1.0))])
	return chosen


func _half_even(value: float) -> int:
	var lower: float = floorf(value)
	if not is_equal_approx(value - lower, 0.5):
		return roundi(value)
	return int(lower) if int(lower) % 2 == 0 else int(lower) + 1


func _save(stage: Stage, pose: String, folder: String, relative: String) -> Dictionary:
	var file: String = pose + ".png"
	var image: Image = stage.native_image()
	image.save_png(folder.path_join(file))
	var screens: Dictionary = {}
	if stage.screen_size != "":
		var screen_folder: String = "screen_" + stage.screen_size
		DirAccess.make_dir_recursive_absolute(folder.path_join(screen_folder))
		var shot: Image = stage.screen_image()
		shot.save_png(folder.path_join(screen_folder).path_join(file))
		screens[stage.screen_size] = {"file": relative.path_join(screen_folder).path_join(file), "size": [shot.get_width(), shot.get_height()], "scale": stage.screen_scale()}
	var fighter: FighterState = stage.subject()
	var points: Dictionary = stage.subject_points()
	var entry: Dictionary = {
		"pose": pose,
		"file": relative.path_join(file),
		"size": [image.get_width(), image.get_height()],
		"state_ticks": fighter.state_ticks,
		"sim_tick": stage.screen.sim.tick,
		"state": FighterState.State.keys()[fighter.state],
		"phase": FighterState.Phase.keys()[fighter.move_phase],
		"frame": stage.frame_name(),
		"category": String(stage.subject_view().rig.body_category),
		"feet": points["feet"],
		"eye": points["eye"],
		"points": points,
		"screens": screens,
	}
	if stage.record_layers:
		entry["layers"] = Layers.pieces(stage.subject_view())
		entry["outside"] = Layers.outside(entry["layers"])
	if stage.record_leftovers:
		entry["leftovers"] = await Leftovers.new().capture(stage, folder, relative, pose)
	if stage.record_blade and pose == Blade.POSE:
		entry["blade"] = await Blade.new().capture(stage, folder, relative)
	return entry
