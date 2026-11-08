class_name EndlessOpsBuilder
extends RefCounted


const ALLY_OFFSET: float = 0.6
const SECRET_SWITCH_DISTANCE: int = 6

enum Secret { NONE, DOOR, FALSE_WALL }


static func map_for(chunk: EndlessOpsChunk, modifiers: PackedInt32Array, shape: int = EndlessOpsRun.Shape.OPEN, secret: int = Secret.NONE, secret_seed: int = 0) -> BlasterOpsArenaData:
	var source: BlasterOpsArenaData = chunk.source.map as BlasterOpsArenaData
	var map: BlasterOpsArenaData = BlasterOpsArenaData.new()
	map.id = chunk.id
	map.title_key = chunk.name_key
	map.tile_size = source.tile_size
	map.tiles = source.tiles
	map.sprites = source.sprites
	map.enemy_sprites = source.enemy_sprites
	map.cover_atlas = source.cover_atlas
	map.player_spawn = _point(chunk.entry, map.tile_size)
	for y in chunk.region.size.y:
		var row: String = ""
		for x in chunk.region.size.x:
			var border: bool = x == 0 or y == 0 or x == chunk.region.size.x - 1 or y == chunk.region.size.y - 1
			row += "#" if border else source.rows[chunk.region.position.y + y].substr(chunk.region.position.x + x, 1)
		map.rows.append(row)
	_apply_shape(map, chunk, shape)
	var cover_scale: float = 1.0
	for index in modifiers:
		cover_scale *= EndlessOpsRun.CATALOG.modifiers[index].cover_scale
	for original in source.covers:
		var cell: Vector2i = original.cell - chunk.region.position
		if cell.x <= 0 or cell.y <= 0 or cell.x >= chunk.region.size.x - 1 or cell.y >= chunk.region.size.y - 1 or map.rows[cell.y].unicode_at(cell.x) == 35:
			continue
		var cover: BlasterOpsCoverData = original.duplicate() as BlasterOpsCoverData
		cover.cell = cell
		cover.door = false
		cover.health *= cover_scale
		map.covers.append(cover)
	_add_secret(map, chunk, secret, secret_seed)
	return map


static func _add_secret(map: BlasterOpsArenaData, chunk: EndlessOpsChunk, secret: int, secret_seed: int) -> void:
	if secret == Secret.NONE:
		return
	var width: int = map.width()
	var height: int = map.rows.size()
	var protected: Dictionary = {}
	for cell in _key_cells(chunk):
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				protected[cell + Vector2i(dx, dy)] = true
	var doors: Array[Vector2i] = []
	for y in range(2, height - 2):
		if _open_cell(map, Vector2i(width - 2, y)) and not protected.has(Vector2i(width - 2, y)):
			doors.append(Vector2i(width - 1, y))
	for x in range(2, width - 2):
		if _open_cell(map, Vector2i(x, height - 2)) and not protected.has(Vector2i(x, height - 2)):
			doors.append(Vector2i(x, height - 1))
	if doors.is_empty():
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = secret_seed
	var door: Vector2i = doors[rng.randi_range(0, doors.size() - 1)]
	var switches: Array[Vector2i] = []
	for y in height:
		for x in width:
			var cell: Vector2i = Vector2i(x, y)
			if map.rows[y].unicode_at(x) == 35 and absi(x - door.x) + absi(y - door.y) >= SECRET_SWITCH_DISTANCE and _touches_open(map, cell):
				switches.append(cell)
	if switches.is_empty():
		return
	var trigger: Vector2i = switches[rng.randi_range(0, switches.size() - 1)]
	var right: bool = door.x == width - 1
	var room: Rect2i = Rect2i(Vector2i(width, door.y - 1), Vector2i(3, 3)) if right else Rect2i(Vector2i(door.x - 1, height), Vector2i(3, 3))
	if right:
		for y in height:
			map.rows[y] += "####"
	else:
		for row in 4:
			map.rows.append("#".repeat(width))
	for y in range(room.position.y, room.end.y):
		for x in range(room.position.x, room.end.x):
			_carve(map, Vector2i(x, y))
	_carve(map, door)
	map.covers.append(_secret_cover(door, true, secret == Secret.FALSE_WALL, false))
	map.covers.append(_secret_cover(trigger, false, false, true))
	map.secret_room = room
	map.secret_cache = room.get_center()


static func _secret_cover(cell: Vector2i, door: bool, hidden: bool, trigger: bool) -> BlasterOpsCoverData:
	var cover: BlasterOpsCoverData = BlasterOpsCoverData.new()
	cover.cell = cell
	cover.health = 1.0
	cover.door = door
	cover.secret = door
	cover.hidden = hidden
	cover.trigger = trigger
	return cover


static func _carve(map: BlasterOpsArenaData, cell: Vector2i) -> void:
	map.rows[cell.y] = map.rows[cell.y].substr(0, cell.x) + "." + map.rows[cell.y].substr(cell.x + 1)


static func _open_cell(map: BlasterOpsArenaData, cell: Vector2i) -> bool:
	if cell.y < 0 or cell.y >= map.rows.size() or cell.x < 0 or cell.x >= map.width():
		return false
	var tile: int = map.rows[cell.y].unicode_at(cell.x)
	if tile == 35 or tile == 67:
		return false
	for cover in map.covers:
		if cover.cell == cell:
			return false
	return true


static func _touches_open(map: BlasterOpsArenaData, cell: Vector2i) -> bool:
	for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if _open_cell(map, cell + step):
			return true
	return false


static func shape_walls(chunk: EndlessOpsChunk, shape: int) -> Array[Vector2i]:
	var size: Vector2i = chunk.region.size
	var walls: Array[Vector2i] = []
	var inner: Rect2i = Rect2i(Vector2i.ONE, size - Vector2i(2, 2))
	match shape:
		EndlessOpsRun.Shape.PILLARS:
			for y in range(3, size.y - 3):
				for x in range(3, size.x - 3):
					if (x - 3) % 6 < 2 and (y - 3) % 5 < 2:
						walls.append(Vector2i(x, y))
		EndlessOpsRun.Shape.CROSS:
			var corner: Vector2i = Vector2i(maxi(size.x / 4, 2), maxi(size.y / 4, 2))
			for y in range(1, size.y - 1):
				for x in range(1, size.x - 1):
					var near_x: bool = x <= corner.x or x >= size.x - 1 - corner.x
					var near_y: bool = y <= corner.y or y >= size.y - 1 - corner.y
					if near_x and near_y:
						walls.append(Vector2i(x, y))
		EndlessOpsRun.Shape.CORNER:
			var reach: Vector2i = Vector2i(size.x * 2 / 5, size.y * 2 / 5)
			var right: bool = chunk.entry.x < size.x / 2
			var bottom: bool = chunk.entry.y < size.y / 2
			for y in range(1, size.y - 1):
				for x in range(1, size.x - 1):
					var in_x: bool = x >= size.x - 1 - reach.x if right else x <= reach.x
					var in_y: bool = y >= size.y - 1 - reach.y if bottom else y <= reach.y
					if in_x and in_y:
						walls.append(Vector2i(x, y))
		EndlessOpsRun.Shape.RING:
			var block: Vector2i = Vector2i(maxi(size.x / 3, 2), maxi(size.y / 3, 2))
			var origin: Vector2i = (size - block) / 2
			for y in range(origin.y, origin.y + block.y):
				for x in range(origin.x, origin.x + block.x):
					walls.append(Vector2i(x, y))
	return walls.filter(func(cell: Vector2i) -> bool: return inner.has_point(cell))


static func _apply_shape(map: BlasterOpsArenaData, chunk: EndlessOpsChunk, shape: int) -> void:
	if shape == EndlessOpsRun.Shape.OPEN:
		return
	var keep: Array[Vector2i] = _key_cells(chunk)
	var protected: Dictionary = {}
	for cell in keep:
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				protected[cell + Vector2i(dx, dy)] = true
	var rows: PackedStringArray = map.rows.duplicate()
	for cell in shape_walls(chunk, shape):
		if not protected.has(cell):
			rows[cell.y] = rows[cell.y].substr(0, cell.x) + "#" + rows[cell.y].substr(cell.x + 1)
	if _connected(rows, keep):
		map.rows = rows


static func _key_cells(chunk: EndlessOpsChunk) -> Array[Vector2i]:
	var cells: Array[Vector2i] = [chunk.entry, chunk.exit, chunk.terminal]
	for spawn in chunk.spawns:
		cells.append(Vector2i(spawn))
	return cells


static func _connected(rows: PackedStringArray, cells: Array[Vector2i]) -> bool:
	var seen: Dictionary = {cells[0]: true}
	var frontier: Array[Vector2i] = [cells[0]]
	while not frontier.is_empty():
		var cell: Vector2i = frontier.pop_back()
		for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + step
			if seen.has(next) or next.y < 0 or next.y >= rows.size() or next.x < 0 or next.x >= rows[next.y].length():
				continue
			var tile: int = rows[next.y].unicode_at(next.x)
			if tile == 35 or tile == 67:
				continue
			seen[next] = true
			frontier.append(next)
	for cell in cells:
		if not seen.has(cell):
			return false
	return true


static func wave_plan(run: EndlessOpsRun, room: EndlessOpsRoom, chunk: EndlessOpsChunk) -> Array:
	var plan: Array = []
	if room.pool.is_empty() or room.waves <= 0 or run.tutorial:
		var fixed: Array = []
		for index in room.enemies.size():
			fixed.append([room.enemies[index], index % maxi(chunk.spawns.size(), 1)])
		if not fixed.is_empty():
			plan.append(fixed)
		return plan
	var node: Dictionary = run.nodes[run.current]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(node.get("wave_seed", node.offer_seed))
	var count: int = mini(room.wave_size + int(floor(node.step * room.wave_growth)), room.wave_cap)
	for wave in room.waves:
		var entries: Array = []
		var start: int = rng.randi_range(0, maxi(chunk.spawns.size() - 1, 0))
		for slot in count + (1 if wave == room.waves - 1 else 0):
			entries.append([room.pool[rng.randi_range(0, room.pool.size() - 1)], (start + slot) % maxi(chunk.spawns.size(), 1)])
		plan.append(entries)
	return plan


static func _point(cell: Vector2i, tile_size: float) -> Vector2:
	return (Vector2(cell) + Vector2.ONE * 0.5) * tile_size


static func _stage(objective: BlasterOpsStageData.Objective, key: String) -> BlasterOpsStageData:
	var stage: BlasterOpsStageData = BlasterOpsStageData.new()
	stage.objective = objective
	stage.title_key = key
	stage.prep_seconds = EndlessOpsRun.CATALOG.stage_prep_seconds
	stage.supply_reward = 0
	stage.repair_on_complete = 0.0
	return stage


static func mission_for(run: EndlessOpsRun) -> BlasterOpsMissionData:
	var catalog: EndlessOpsCatalog = EndlessOpsRun.CATALOG
	var node: Dictionary = run.nodes[run.current]
	var chunk: EndlessOpsChunk = catalog.chunks[node.chunk]
	var room: EndlessOpsRoom = run.room()
	var mission: BlasterOpsMissionData = BlasterOpsMissionData.new()
	mission.id = StringName("endless_%d_%d" % [run.seed_value, run.current])
	mission.title_key = room.name_key
	mission.briefing_key = "ENDLESS_INTRO"
	mission.objective = InfiltrationMissionData.Objective.INCURSION
	mission.map = map_for(chunk, run.modifiers, int(node.get("shape", EndlessOpsRun.Shape.OPEN)), int(node.get("secret", Secret.NONE)), int(node.get("secret_seed", 0)))
	mission.tutorial = run.tutorial
	mission.intermission_seconds = catalog.stage_prep_seconds
	mission.enemy_damage_scale = catalog.tutorial_damage_scale if run.tutorial else catalog.damage_scale
	mission.extraction = _point(chunk.exit, mission.map.tile_size)
	mission.extraction_radius = catalog.extraction_radius
	mission.barrier_charges = run.barriers
	var speed_scale: float = 1.0
	for index in run.modifiers:
		speed_scale *= catalog.modifiers[index].speed_scale
	var boss: EndlessOpsBoss = run.boss_data() if room.kind == EndlessOpsRoom.Kind.BOSS else null
	var plan: Array = wave_plan(run, room, chunk)
	if boss != null:
		plan = [[[boss.phases[0].enemy, 0]]]
	for entries in plan:
		var wave: BlasterOpsWaveData = BlasterOpsWaveData.new()
		for entry in entries:
			wave.indices.append(mission.map.enemies.size())
			mission.map.enemies.append(_placement(entry[0], chunk.spawns[entry[1]], mission.map.tile_size, speed_scale))
		mission.waves.append(wave)
	if not mission.waves.is_empty():
		mission.waves[-1].final_wave = true
	_add_allies(run, mission)
	if run.tutorial and node.step == 0:
		for original in catalog.tutorial_actions:
			mission.stages.append(original.duplicate() as BlasterOpsStageData)
	var main: BlasterOpsStageData = _stage(BlasterOpsStageData.Objective.CLEAR, "ENDLESS_CLEAR")
	if room.kind in [EndlessOpsRoom.Kind.REST, EndlessOpsRoom.Kind.EVENT]:
		main.objective = BlasterOpsStageData.Objective.INTERACT
		main.title_key = "ENDLESS_REST" if room.kind == EndlessOpsRoom.Kind.REST else "ENDLESS_EVENT_%d" % node.event
		mission.terminals.append(_point(chunk.terminal, mission.map.tile_size))
		main.terminals.append(0)
	elif room.kind == EndlessOpsRoom.Kind.BOSS:
		mission.kind = BlasterOpsMissionData.Kind.BOSS
		mission.phase_target = 0
		for phase in (boss.phases if boss != null else room.phases):
			var local: BlasterOpsPhaseData = phase.duplicate() as BlasterOpsPhaseData
			local.enemy = phase.enemy.duplicate() as BlasterOpsEnemyData
			local.enemy.speed *= speed_scale
			local.summon_wave = -1
			if not phase.summons.is_empty():
				var opening: bool = mission.phases.is_empty()
				var summon: BlasterOpsWaveData = mission.waves[0] if opening else BlasterOpsWaveData.new()
				for index in phase.summons.size():
					summon.indices.append(mission.map.enemies.size())
					mission.map.enemies.append(_placement(phase.summons[index], chunk.spawns[(index + 1) % chunk.spawns.size()], mission.map.tile_size, speed_scale))
				if not opening:
					local.summon_wave = mission.waves.size()
					mission.waves.append(summon)
			mission.phases.append(local)
		main.objective = BlasterOpsStageData.Objective.BOSS
		main.title_key = "ENDLESS_BOSS"
	if not plan.is_empty():
		main.first_wave = 0
		main.last_wave = 0 if room.kind == EndlessOpsRoom.Kind.BOSS else plan.size() - 1
		main.wave_gap_seconds = 0.0 if room.kind == EndlessOpsRoom.Kind.BOSS or plan.size() < 2 else catalog.wave_gap_seconds
	mission.stages.append(main)
	if run.tutorial and node.step == 4:
		var hold: BlasterOpsStageData = _stage(BlasterOpsStageData.Objective.HOLD, "ENDLESS_T_HOLD")
		hold.zone = _point(chunk.terminal, mission.map.tile_size)
		hold.zone_radius = catalog.extraction_radius
		hold.hold_seconds = catalog.tutorial_hold_seconds
		hold.first_wave = mission.waves.size()
		hold.wave_gap_seconds = catalog.tutorial_hold_gap_seconds
		for wave_index in catalog.tutorial_hold_waves:
			var wave: BlasterOpsWaveData = BlasterOpsWaveData.new()
			for index in catalog.tutorial_hold_room.enemies.size():
				var placement: InfiltrationEnemyPlacement = InfiltrationEnemyPlacement.new()
				placement.reinforcement = true
				placement.enemy = catalog.tutorial_hold_room.enemies[index].duplicate() as BlasterOpsEnemyData
				placement.enemy.speed *= speed_scale
				placement.position = (chunk.spawns[index] + Vector2.ONE * 0.5) * mission.map.tile_size
				wave.indices.append(mission.map.enemies.size())
				mission.map.enemies.append(placement)
			mission.waves.append(wave)
		hold.last_wave = mission.waves.size() - 1
		mission.stages.append(hold)
		var clear: BlasterOpsStageData = _stage(BlasterOpsStageData.Objective.CLEAR, "ENDLESS_CLEAR")
		clear.last_wave = hold.last_wave
		mission.stages.append(clear)
	return mission


static func _placement(enemy: BlasterOpsEnemyData, cell: Vector2, tile_size: float, speed_scale: float) -> InfiltrationEnemyPlacement:
	var placement: InfiltrationEnemyPlacement = InfiltrationEnemyPlacement.new()
	placement.reinforcement = true
	placement.enemy = enemy.duplicate() as BlasterOpsEnemyData
	placement.enemy.speed *= speed_scale
	placement.position = (cell + Vector2.ONE * 0.5) * tile_size
	return placement


static func _add_allies(run: EndlessOpsRun, mission: BlasterOpsMissionData) -> void:
	mission.prisoners_join = true
	for index in run.allies.size():
		var role: BlasterOpsAllyData = ally_role(run.allies[index])
		if role == null:
			continue
		var side: float = ALLY_OFFSET if index % 2 == 0 else -ALLY_OFFSET
		mission.prisoner_spawns.append(mission.map.player_spawn + Vector2(-ALLY_OFFSET, side) * mission.map.tile_size)
		mission.ally_roles.append(role)


static func ally_role(id: StringName) -> BlasterOpsAllyData:
	for event in EndlessOpsRun.CATALOG.events:
		for role in event.allies:
			if role.id == id:
				return role
	return null


static func event_power(id: StringName) -> BlasterOpsPowerData:
	for event in EndlessOpsRun.CATALOG.events:
		for power in event.powers:
			if power.power.id == id:
				return power
	return null


static func configuration(run: EndlessOpsRun) -> BlasterOpsConfig:
	var config: BlasterOpsConfig = BlasterOpsTraining.CONFIG.duplicate() as BlasterOpsConfig
	config.duel_config = config.duel_config.duplicate() as CombatConfig
	var armed: bool = run.has_blaster()
	config.swing_damage *= EndlessOpsRun.CATALOG.blade_damage_scale
	for index in run.levels.size():
		var upgrade: EndlessOpsUpgrade = EndlessOpsRun.CATALOG.upgrades[index]
		var alternative: bool = not armed and upgrade.blade_property != &""
		var property: StringName = upgrade.blade_property if alternative else upgrade.property
		var amount: float = upgrade.blade_amount if alternative else upgrade.amount
		var additive: bool = upgrade.blade_additive if alternative else upgrade.additive
		if property in [&"fire_interval", &"power_cooldown"]:
			continue
		var target: Resource = config.duel_config if property == &"parry_window" else config
		var base: float = float(target.get(property))
		target.set(property, base + amount * run.levels[index] if additive else base * (1.0 + amount * run.levels[index]))
	return config


static func equipment(run: EndlessOpsRun) -> BlasterOpsLoadout:
	var hero: CharacterData = CharacterRoster.character(run.character_id)
	var loadout: BlasterOpsLoadout = BlasterOpsTraining.mission_loadout(hero, run.weapon_id).duplicate() as BlasterOpsLoadout
	loadout.extra_powers = loadout.extra_powers.duplicate()
	for index in run.levels.size():
		var upgrade: EndlessOpsUpgrade = EndlessOpsRun.CATALOG.upgrades[index]
		var scale: float = 1.0 + upgrade.amount * run.levels[index]
		if upgrade.property == &"fire_interval":
			loadout.fire_interval *= scale
		elif upgrade.property == &"power_cooldown":
			for slot in loadout.slot_count():
				var power: BlasterOpsPowerData = loadout.slot(slot).duplicate() as BlasterOpsPowerData
				power.cooldown *= scale
				if slot == 0:
					loadout.power = power
				else:
					loadout.extra_powers[slot - 1] = power
	for id in run.powers:
		var extra: BlasterOpsPowerData = event_power(id)
		if extra != null and loadout.slot_count() < BlasterOpsTraining.MAX_POWER_SLOTS:
			loadout.extra_powers.append(extra)
	_weaken_heal(loadout)
	for index in run.modifiers:
		loadout.heat_per_shot *= EndlessOpsRun.CATALOG.modifiers[index].heat_scale
	return loadout


static func _weaken_heal(loadout: BlasterOpsLoadout) -> void:
	for slot in loadout.slot_count():
		var entry: BlasterOpsPowerData = loadout.slot(slot)
		if entry == null or entry.effect != BlasterOpsPowerData.Effect.HEAL:
			continue
		var weaker: BlasterOpsPowerData = entry.duplicate() as BlasterOpsPowerData
		weaker.effect_scale *= EndlessOpsRun.CATALOG.heal_effect_scale
		weaker.cooldown *= EndlessOpsRun.CATALOG.heal_cooldown_scale
		if slot == 0:
			loadout.power = weaker
		else:
			loadout.extra_powers[slot - 1] = weaker
