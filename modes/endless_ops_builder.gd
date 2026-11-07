class_name EndlessOpsBuilder
extends RefCounted


static func map_for(chunk: EndlessOpsChunk, modifiers: PackedInt32Array) -> BlasterOpsArenaData:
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
	var cover_scale: float = 1.0
	for index in modifiers:
		cover_scale *= EndlessOpsRun.CATALOG.modifiers[index].cover_scale
	for original in source.covers:
		var cell: Vector2i = original.cell - chunk.region.position
		if cell.x <= 0 or cell.y <= 0 or cell.x >= chunk.region.size.x - 1 or cell.y >= chunk.region.size.y - 1:
			continue
		var cover: BlasterOpsCoverData = original.duplicate() as BlasterOpsCoverData
		cover.cell = cell
		cover.door = false
		cover.health *= cover_scale
		map.covers.append(cover)
	return map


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
	mission.map = map_for(chunk, run.modifiers)
	mission.tutorial = run.tutorial
	mission.intermission_seconds = catalog.stage_prep_seconds
	mission.enemy_damage_scale = catalog.tutorial_damage_scale if run.tutorial else catalog.damage_scale
	mission.extraction = _point(chunk.exit, mission.map.tile_size)
	mission.extraction_radius = catalog.extraction_radius
	mission.barrier_charges = run.barriers
	var speed_scale: float = 1.0
	for index in run.modifiers:
		speed_scale *= catalog.modifiers[index].speed_scale
	for index in room.enemies.size():
		var placement: InfiltrationEnemyPlacement = InfiltrationEnemyPlacement.new()
		placement.reinforcement = true
		placement.enemy = room.enemies[index].duplicate() as BlasterOpsEnemyData
		placement.enemy.speed *= speed_scale
		placement.position = (chunk.spawns[index] + Vector2.ONE * 0.5) * mission.map.tile_size
		mission.map.enemies.append(placement)
	if not room.enemies.is_empty():
		var wave: BlasterOpsWaveData = BlasterOpsWaveData.new()
		wave.final_wave = true
		for index in room.enemies.size():
			wave.indices.append(index)
		mission.waves.append(wave)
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
		for phase in room.phases:
			var local: BlasterOpsPhaseData = phase.duplicate() as BlasterOpsPhaseData
			local.enemy = phase.enemy.duplicate() as BlasterOpsEnemyData
			local.enemy.speed *= speed_scale
			mission.phases.append(local)
		main.objective = BlasterOpsStageData.Objective.BOSS
		main.title_key = "ENDLESS_BOSS"
	if not room.enemies.is_empty():
		main.first_wave = 0
		main.last_wave = 0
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


static func configuration(run: EndlessOpsRun) -> BlasterOpsConfig:
	var config: BlasterOpsConfig = BlasterOpsTraining.CONFIG.duplicate() as BlasterOpsConfig
	config.duel_config = config.duel_config.duplicate() as CombatConfig
	var armed: bool = run.has_blaster()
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
	for index in run.modifiers:
		loadout.heat_per_shot *= EndlessOpsRun.CATALOG.modifiers[index].heat_scale
	return loadout
