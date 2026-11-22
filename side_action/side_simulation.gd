class_name SideSimulation
extends MatchSimulation

const CONFIG: SideConfig = preload("res://data/side/side_config.tres")
const BOSS_INDEX: int = 1
const SideSectionData = SideLevelData.SideSectionData
const SideDeviceData = SideLevelData.SideDeviceData
const SideObjectiveData = preload("res://data/side/side_objective_data.gd")
const RectIndex = preload("res://side_action/side_rect_index.gd")
const NO_ENEMY: int = -1

var level: SideLevelData
var settings: SideConfig
var player: FighterState
var actor_count: int
var dropped_platform: PackedInt32Array
var target_indices: PackedInt32Array
var swing_contacts: PackedInt64Array
var checkpoint: int = -1
var completed: bool = false
var won: bool = false
var damage_taken: float = 0.0
var pit_falls: int = 0
var platform_drops: int = 0
var tutorial: SideTutorial
var collected: bool = false
var boss_engaged: bool = false
var section: int = 0
var sections: Array[SideSectionData] = []
var enemy_slot: PackedInt32Array
var slot_enemy: PackedInt32Array
var slot_template: PackedInt32Array
var enemy_spawned: PackedByteArray
var section_done: PackedByteArray
var device_on: PackedByteArray
var device_struck: PackedByteArray
var device_health: PackedFloat32Array
var objective_ticks: int = 0
var objective_failed: bool = false
var event_overflows: int = 0
var aim_ticks: PackedInt32Array
var capsules: PackedByteArray
var grenade_armed: PackedByteArray
var solids: Array[Rect2] = []
var solid_index: RectIndex = RectIndex.new()
var one_way_index: RectIndex = RectIndex.new()
var _inputs: Array[Intent] = []
var _pair_inputs: Array[Intent] = [Intent.new(), Intent.new()]
var _contacts: SideContacts
var _overflow_event: CombatEvent = CombatEvent.new()


func _init(combat: CombatConfig, stage: SideLevelData, character: CharacterData, match_seed: int = 1, side_config: SideConfig = CONFIG) -> void:
	super(_world_config(combat, stage), _side_rules(), _cast(stage, character, side_config.actor_capacity), match_seed)
	level = stage
	if level.boss_section.has_area():
		assert(not level.enemies.is_empty() and level.enemies[0].tactic == SideEnemyData.Tactic.BOSS)
	settings = side_config
	actor_count = fighters.size() - 1
	player = fighters[0]
	_prepare_sections()
	dropped_platform.resize(actor_count)
	target_indices.resize(actor_count)
	swing_contacts.resize(actor_count)
	hazard_groups_hit.resize(actor_count + 1)
	for i in actor_count:
		_inputs.append(Intent.new())
	while projectiles.size() < settings.projectile_capacity:
		projectiles.append(Projectile.new())
	while events.size() < settings.event_capacity:
		events.append(CombatEvent.new())
	_contacts = SideContacts.new(actor_count)
	if level.tutorial:
		tutorial = SideTutorial.new()
	start_match()


static func _world_config(combat: CombatConfig, stage: SideLevelData) -> CombatConfig:
	var local: CombatConfig = combat.duplicate() as CombatConfig
	local.arena_width = 2.0 * maxf(absf(stage.world_bounds.position.x), absf(stage.world_bounds.end.x))
	return local


static func _side_rules() -> MatchRules:
	var capabilities: MatchRules = MatchRules.new()
	capabilities.rounds_to_win = 1
	capabilities.blade_lock = false
	capabilities.finishers = false
	capabilities.wounds = false
	capabilities.round_intro = false
	return capabilities


static func _cast(stage: SideLevelData, character: CharacterData, capacity: int) -> Array[CharacterData]:
	var plan: PackedInt32Array = slot_plan(stage)
	var slots: int = 0
	for slot in plan:
		slots = maxi(slots, slot)
	assert(slots + 1 <= capacity and capacity <= 32)
	var resolved: CharacterData = CharacterResolver.resolve(character)
	var cast: Array[CharacterData] = [resolved]
	for slot in range(1, slots + 1):
		cast.append(CharacterResolver.resolve(stage.enemies[plan.find(slot)].character))
	cast.append(resolved)
	return cast


static func slot_plan(stage: SideLevelData) -> PackedInt32Array:
	var plan: PackedInt32Array = []
	plan.resize(stage.enemies.size())
	var order: Array[int] = []
	for index in stage.enemies.size():
		if stage.enemies[index].tactic == SideEnemyData.Tactic.BOSS:
			order.append(index)
			break
	for index in stage.enemies.size():
		if not order.has(index):
			order.append(index)
	var keys: PackedStringArray = []
	var used: Array[PackedInt32Array] = []
	for index in order:
		var enemy: SideEnemyData = stage.enemies[index]
		var key: String = "%s|%d|%d|%d" % [enemy.character.resource_path, enemy.outfit_index, enemy.tactic, int(enemy.armored)]
		var chosen: int = -1
		for slot in keys.size():
			if keys[slot] == key and not used[slot].has(enemy.section):
				chosen = slot
				break
		if chosen < 0:
			keys.append(key)
			used.append(PackedInt32Array())
			chosen = keys.size() - 1
		used[chosen].append(enemy.section)
		plan[index] = chosen + 1
	return plan


func _prepare_sections() -> void:
	sections.assign(level.sections)
	if sections.is_empty():
		sections.append(SideSectionData.new())
	enemy_slot = slot_plan(level)
	slot_enemy.resize(actor_count)
	slot_template.resize(actor_count)
	slot_template.fill(NO_ENEMY)
	for index in enemy_slot.size():
		if slot_template[enemy_slot[index]] == NO_ENEMY:
			slot_template[enemy_slot[index]] = index
	enemy_spawned.resize(level.enemies.size())
	aim_ticks.resize(actor_count)
	grenade_armed.resize(actor_count)
	section_done.resize(sections.size())
	capsules.resize(sections.size())
	device_on.resize(level.devices.size())
	device_struck.resize(level.devices.size())
	device_health.resize(level.devices.size())
	one_way_index.build(level.one_way_platforms, level.world_bounds, settings.terrain_cell_width)


func slot_data(index: int) -> SideEnemyData:
	return level.enemies[slot_template[index]] if index > 0 and index < actor_count else null


func occupant(index: int) -> SideEnemyData:
	return level.enemies[slot_enemy[index]] if index > 0 and index < actor_count and slot_enemy[index] != NO_ENEMY else null


func current_section() -> SideSectionData:
	return sections[section]


func current_objective() -> SideObjectiveData:
	return sections[section].objective


func start_match() -> void:
	tick = 0
	round_tick = 0
	phase = Phase.FIGHT
	match_winner = NO_WINNER
	checkpoint = -1
	completed = false
	won = false
	damage_taken = 0.0
	pit_falls = 0
	platform_drops = 0
	collected = false
	cinematic_ticks = 0
	cinematic_ko = false
	long_cinematic = false
	lock_cooldown_ticks = 0
	_set_boss_engaged(false)
	if tutorial != null:
		tutorial.step = SideTutorial.Step.MOVE
	event_count = 0
	rng.seed = seed_value
	dropped_platform.fill(-1)
	target_indices.fill(-1)
	swing_contacts.fill(0)
	section = 0
	objective_ticks = 0
	objective_failed = false
	event_overflows = 0
	section_done.fill(0)
	capsules.fill(0)
	enemy_spawned.fill(0)
	slot_enemy.fill(NO_ENEMY)
	aim_ticks.fill(0)
	grenade_armed.fill(0)
	device_on.fill(0)
	device_struck.fill(0)
	for index in level.devices.size():
		device_health[index] = level.devices[index].health
	_rebuild_solids()
	_place(player, level.start_position, level.start_facing)
	for index in range(1, actor_count):
		_park(fighters[index])
	_park(fighters[actor_count])
	_enter_section(0)
	for projectile in projectiles:
		projectile.active = false
	for hazard in hazards:
		hazard.active = false
	for index in hazard_groups_hit.size():
		hazard_groups_hit[index] = PackedInt32Array()
	hazard_group_counter = 0
	_update_targets()


func _park(fighter: FighterState) -> void:
	fighter.reset_for_round(level.world_bounds.end.x + config.arena_width, -1)
	fighter.health = 0.0
	fighter.state = FighterState.State.DEAD


func _spawn(enemy_index: int) -> void:
	var data: SideEnemyData = level.enemies[enemy_index]
	var slot: int = enemy_slot[enemy_index]
	var enemy: FighterState = fighters[slot]
	slot_enemy[slot] = enemy_index
	enemy_spawned[enemy_index] = 1
	_place(enemy, data.spawn, data.facing)
	enemy.health = maxf(1.0, enemy.max_health * data.health_ratio)
	aim_ticks[slot] = 0
	grenade_armed[slot] = 0
	if not data.powers.is_empty():
		enemy.equip_powers(data.powers)
		enemy.flow = config.flow.maximum


func _enter_section(index: int) -> void:
	for slot in range(1, actor_count):
		var holder: int = slot_enemy[slot]
		if holder != NO_ENEMY and level.enemies[holder].section < index:
			slot_enemy[slot] = NO_ENEMY
			_park(fighters[slot])
	for enemy_index in level.enemies.size():
		var data: SideEnemyData = level.enemies[enemy_index]
		if data.section == index and data.wave == 0:
			_spawn(enemy_index)


func _rebuild_solids() -> void:
	solids.assign(level.platforms)
	for index in level.devices.size():
		var device: SideDeviceData = level.devices[index]
		if (device.solid_when_off() and device_on[index] == 0) or (device.solid_when_on() and device_on[index] == 1):
			solids.append(device.rect)
	solid_index.build(solids, level.world_bounds, settings.terrain_cell_width)


func _place(fighter: FighterState, at: Vector2, facing: int) -> void:
	fighter.reset_for_round(at.x, facing)
	fighter.y = at.y
	fighter.on_ground = SideBodyResolver.supporting_platform(self, fighter) != -1
	if not fighter.on_ground:
		fighter.state = FighterState.State.JUMPING
	fighter.flow = config.flow.round_start if rules.powers else 0.0


func target_of(fighter: FighterState) -> FighterState:
	if fighter.index >= actor_count or not fighter.is_alive():
		return null
	var index: int = target_indices[fighter.index]
	if index >= 0 and fighters[index].is_alive():
		return fighters[index]
	return null


func opponent_of(fighter: FighterState) -> FighterState:
	var target: FighterState = target_of(fighter)
	return target if target != null else fighters[actor_count]


func _update_targets() -> void:
	var nearest: float = INF
	target_indices[0] = -1
	for index in range(1, actor_count):
		var enemy: FighterState = fighters[index]
		target_indices[index] = 0 if player.is_alive() and enemy.is_alive() else -1
		if not player.is_alive() or not combatant_active(index):
			continue
		var distance: float = Vector2(enemy.x - player.x, enemy.y - player.y).length_squared()
		if distance < nearest:
			nearest = distance
			target_indices[0] = index


func step(first_intent: Intent, second_intent: Intent) -> void:
	_pair_inputs[0] = first_intent
	_pair_inputs[1] = second_intent
	advance(_pair_inputs)


func advance(intents: Array[Intent]) -> void:
	event_count = 0
	if completed:
		return
	tick += 1
	if cinematic_ticks > 0:
		cinematic_ticks -= 1
		ProjectileSystem.drift(self)
		return
	round_tick += 1
	_update_section()
	_update_boss_section()
	_update_targets()
	for index in actor_count:
		var fighter: FighterState = fighters[index]
		if not combatant_active(index):
			continue
		var source: Intent = intents[index] if index < intents.size() else _neutral_intent
		var input: Intent = _inputs[index]
		input.copy_from(source)
		if fighter.twisted_ticks > 0:
			input.move_x = -input.move_x
		fighter.input_idle = input.held == 0 and input.move_x == 0
		if index > 0:
			_aim_rule(index, fighter, input)
		_prepare_movement(fighter, input)
		ActionStarter.update_buffer(self, fighter, input)
	for index in actor_count:
		var fighter: FighterState = fighters[index]
		if combatant_active(index):
			_step_fighter(fighter, _inputs[index])
	_throw_grenades()
	for first in actor_count:
		if not combatant_active(first):
			continue
		for second in range(first + 1, actor_count):
			if combatant_active(second):
				SideBodyResolver.separate(self, fighters[first], fighters[second])
	_contacts.resolve(self)
	SINGULARITY.step(self)
	if boss_engaged:
		BladeLockResolver.step(self)
		BladePress.observe(self)
	if lock_cooldown_ticks > 0:
		lock_cooldown_ticks -= 1
	if tutorial != null:
		tutorial.observe(self)
	_update_devices()
	_update_objective()
	_resolve_level()


func combatant_active(index: int) -> bool:
	if not fighters[index].is_alive():
		return false
	if index == 0 or index >= actor_count:
		return index == 0
	if slot_enemy[index] == NO_ENEMY or level.enemies[slot_enemy[index]].section != section:
		return false
	return index != boss_index() or not boss_area().has_area() or boss_engaged


func boss_index() -> int:
	for index in range(1, actor_count):
		var holder: int = slot_enemy[index]
		if holder != NO_ENEMY and level.enemies[holder].section == section and level.enemies[holder].tactic == SideEnemyData.Tactic.BOSS:
			return index
	return BOSS_INDEX if level.boss_section.has_area() else NO_ENEMY


func boss_area() -> Rect2:
	var objective: SideObjectiveData = current_objective()
	if objective != null and objective.kind == SideObjectiveData.Kind.BOSS:
		return sections[section].arena
	return level.boss_section


func movement_bounds(fighter: FighterState) -> Rect2:
	var bounds: Rect2 = level.world_bounds
	if fighter == player:
		bounds = _section_bounds(bounds)
	elif _held_by_arena(fighter):
		var arena: Rect2 = sections[section].arena
		bounds = Rect2(arena.position.x, bounds.position.y, arena.size.x, bounds.size.y)
	var area: Rect2 = boss_area()
	var boss: int = boss_index()
	if not area.has_area() or (fighter != player and fighter.index != boss):
		return bounds
	if boss_engaged:
		return area
	if fighter == player and _besides_boss_alive():
		bounds.size.x = minf(bounds.end.x, area.position.x) - bounds.position.x
	return bounds


func _held_by_arena(fighter: FighterState) -> bool:
	var data: SideSectionData = sections[section]
	if fighter.index >= actor_count or not data.arena.has_area() or not _gating(section) or data.objective.kind == SideObjectiveData.Kind.BOSS:
		return false
	var holder: int = slot_enemy[fighter.index]
	return holder != NO_ENEMY and level.enemies[holder].section == section


func _section_bounds(bounds: Rect2) -> Rect2:
	var data: SideSectionData = sections[section]
	if not _gating(section):
		return bounds
	if data.arena.has_area() and data.objective.kind != SideObjectiveData.Kind.BOSS and player.x >= data.arena.position.x:
		return Rect2(data.arena.position.x, bounds.position.y, minf(data.arena.end.x, bounds.end.x) - data.arena.position.x, bounds.size.y)
	if section + 1 < sections.size():
		bounds.size.x = minf(bounds.end.x, sections[section + 1].start_x) - bounds.position.x
	return bounds


func _gating(index: int) -> bool:
	var objective: SideObjectiveData = sections[index].objective
	return objective != null and objective.gates() and section_done[index] == 0


func gate_closed() -> bool:
	return (boss_area().has_area() and (boss_engaged or _besides_boss_alive())) or _gating(section)


func _besides_boss_alive() -> bool:
	var boss: int = boss_index()
	for index in range(1, actor_count):
		if index != boss and fighters[index].is_alive() and slot_enemy[index] != NO_ENEMY and level.enemies[slot_enemy[index]].section == section:
			return true
	return false


func _update_boss_section() -> void:
	var area: Rect2 = boss_area()
	var index: int = boss_index()
	if not area.has_area() or index == NO_ENEMY:
		return
	var boss: FighterState = fighters[index]
	if boss_engaged:
		if not boss.is_alive():
			_set_boss_engaged(false)
	elif boss.is_alive() and player.x >= area.position.x and not _besides_boss_alive():
		_set_boss_engaged(true)


func _update_section() -> void:
	while section + 1 < sections.size() and player.x >= sections[section + 1].start_x and not _gating(section):
		var objective: SideObjectiveData = sections[section].objective
		if objective == null or objective.kind == SideObjectiveData.Kind.REACH:
			section_done[section] = 1
		section += 1
		objective_ticks = 0
		_enter_section(section)


func _update_devices() -> void:
	var striking: bool = player.is_alive() and player.is_active() and player.move != null
	var reach: Rect2 = CombatGeometry.hitbox(config, player, player.move) if striking else Rect2()
	for index in level.devices.size():
		var device: SideDeviceData = level.devices[index]
		if not striking:
			device_struck[index] = 0
			continue
		if device.section != section or device_on[index] == 1 or device_struck[index] == 1 or not reach.intersects(device.rect):
			continue
		device_struck[index] = 1
		if device.triggered_by_strike():
			_switch_device(index)
		elif device.kind == SideDeviceData.Kind.GENERATOR:
			device_health[index] -= player.move.damage
			if device_health[index] <= 0.0:
				_switch_device(index)


func _switch_device(index: int) -> void:
	device_on[index] = 1
	for target in level.devices[index].opens:
		device_on[target] = 1
	_rebuild_solids()


func _update_objective() -> void:
	var objective: SideObjectiveData = current_objective()
	if objective == null or section_done[section] == 1 or not player.is_alive():
		return
	var at: Vector2 = Vector2(player.x, player.y)
	var done: bool = false
	match objective.kind:
		SideObjectiveData.Kind.REACH:
			done = objective.area.has_area() and objective.area.has_point(at)
		SideObjectiveData.Kind.CLEAR:
			_next_wave()
			done = _section_cleared(section)
		SideObjectiveData.Kind.INTERACT, SideObjectiveData.Kind.DESTROY, SideObjectiveData.Kind.RESCUE:
			done = _devices_done(objective.device_kinds())
		SideObjectiveData.Kind.HOLD:
			if objective.area.has_point(at):
				objective_ticks += 1
			_spawn_waves(objective)
			done = objective_ticks >= Ticks.from_seconds(objective.seconds)
		SideObjectiveData.Kind.ESCAPE:
			objective_ticks += 1
			done = objective.area.has_point(at)
			if not done and objective_ticks > Ticks.from_seconds(objective.seconds):
				objective_failed = true
				_finish(false)
		SideObjectiveData.Kind.BOSS:
			var boss: int = boss_index()
			done = _section_cleared(section) if boss == NO_ENEMY else not fighters[boss].is_alive()
	if done:
		section_done[section] = 1


func objective_progress() -> float:
	var objective: SideObjectiveData = current_objective()
	if objective == null:
		return -1.0
	if section_done[section] == 1:
		return 1.0
	match objective.kind:
		SideObjectiveData.Kind.HOLD:
			return clampf(float(objective_ticks) / maxf(Ticks.from_seconds(objective.seconds), 1.0), 0.0, 1.0)
		SideObjectiveData.Kind.ESCAPE:
			return clampf(1.0 - float(objective_ticks) / maxf(Ticks.from_seconds(objective.seconds), 1.0), 0.0, 1.0)
		SideObjectiveData.Kind.INTERACT, SideObjectiveData.Kind.DESTROY, SideObjectiveData.Kind.RESCUE:
			var kinds: Array[int] = objective.device_kinds()
			var total: int = 0
			var on: int = 0
			for index in level.devices.size():
				if level.devices[index].section == section and kinds.has(level.devices[index].kind):
					total += 1
					on += device_on[index]
			return float(on) / maxf(total, 1.0)
	return -1.0


func _spawn_waves(objective: SideObjectiveData) -> void:
	for index in level.enemies.size():
		var data: SideEnemyData = level.enemies[index]
		if data.section != section or data.wave <= 0 or enemy_spawned[index] == 1 or data.wave > objective.wave_seconds.size():
			continue
		if objective_ticks >= Ticks.from_seconds(objective.wave_seconds[data.wave - 1]):
			_spawn(index)


func _next_wave() -> void:
	var pending: int = 0
	for index in level.enemies.size():
		var data: SideEnemyData = level.enemies[index]
		if data.section != section or enemy_spawned[index] == 0:
			continue
		var slot: int = enemy_slot[index]
		if slot_enemy[slot] == index and fighters[slot].is_alive():
			return
	for index in level.enemies.size():
		var data: SideEnemyData = level.enemies[index]
		if data.section == section and data.wave > 0 and enemy_spawned[index] == 0 and (pending == 0 or data.wave == pending):
			pending = data.wave
			_spawn(index)


func _collect_capsules() -> void:
	var at: Vector2 = Vector2(player.x, player.y)
	var radius: float = settings.loot_radius * settings.loot_radius
	var any: bool = false
	var all: bool = true
	for index in sections.size():
		if not sections[index].has_loot:
			continue
		any = true
		if capsules[index] == 0 and at.distance_squared_to(sections[index].loot_position) <= radius:
			capsules[index] = 1
		all = all and capsules[index] == 1
	if any:
		collected = all


func has_section_loot() -> bool:
	for data in sections:
		if data.has_loot:
			return true
	return false


func capsules_taken() -> int:
	var total: int = 0
	for taken in capsules:
		total += taken
	return total


func _section_cleared(index: int) -> bool:
	for enemy_index in level.enemies.size():
		if level.enemies[enemy_index].section != index:
			continue
		if enemy_spawned[enemy_index] == 0:
			return false
		var slot: int = enemy_slot[enemy_index]
		if slot_enemy[slot] == enemy_index and fighters[slot].is_alive():
			return false
	return true


func _devices_done(kinds: Array[int]) -> bool:
	for index in level.devices.size():
		var device: SideDeviceData = level.devices[index]
		if device.section == section and kinds.has(device.kind) and device_on[index] == 0:
			return false
	return true


func objectives_open() -> bool:
	for index in sections.size():
		if _gating(index):
			return true
		var objective: SideObjectiveData = sections[index].objective
		if objective != null and objective.kind == SideObjectiveData.Kind.ESCAPE and section_done[index] == 0:
			return true
	return false


func objectives_done() -> int:
	var total: int = 0
	for index in sections.size():
		if sections[index].objective != null:
			total += section_done[index]
	return total


func _set_boss_engaged(enabled: bool) -> void:
	boss_engaged = enabled
	rules.blade_lock = enabled
	rules.wounds = enabled
	rules.finishers = enabled
	if not enabled:
		BladePress.reset(self)


func _aim_rule(index: int, fighter: FighterState, input: Intent) -> void:
	var data: SideEnemyData = occupant(index)
	if data == null or data.tactic != SideEnemyData.Tactic.SNIPER:
		return
	var ready: bool = aim_ticks[index] >= Ticks.from_seconds(data.aim_seconds)
	if input.was_pressed(Intent.Command.SPECIAL) and ready and fighter.is_free():
		aim_ticks[index] = 0
		return
	input.pressed &= ~Intent.Command.SPECIAL
	if input.is_held(Intent.Command.SPECIAL) and fighter.is_free() and fighter.on_ground:
		aim_ticks[index] += 1
		input.move_x = 0
	else:
		aim_ticks[index] = 0


func aim_locked(index: int) -> bool:
	var data: SideEnemyData = occupant(index)
	return data != null and aim_ticks[index] >= Ticks.from_seconds(maxf(data.aim_seconds - data.lock_seconds, 0.0))


func _throw_grenades() -> void:
	for index in range(1, actor_count):
		var data: SideEnemyData = occupant(index)
		if data == null or data.tactic != SideEnemyData.Tactic.GRENADIER or not combatant_active(index):
			continue
		var thrower: FighterState = fighters[index]
		if not thrower.is_active():
			grenade_armed[index] = 0
			continue
		if grenade_armed[index] == 1:
			continue
		grenade_armed[index] = 1
		var target: float = player.x + (player.vx * settings.grenade_lead_seconds if player.on_ground else player.vx * settings.grenade_lead_seconds * 2.0)
		spawn_hazard(Hazard.Kind.ROCK_DROP, thrower, target, data.grenade_radius, data.grenade_delay, next_hazard_group(), data.grenade_damage, settings.grenade_power)


func _prepare_movement(fighter: FighterState, input: Intent) -> void:
	if fighter.freeze_ticks > 0:
		return
	if fighter.is_free() or fighter.state == FighterState.State.JUMPING:
		_face_input(fighter, input.move_x)
	if not input.was_pressed(Intent.Command.JUMP) or (not fighter.is_free() and fighter.state != FighterState.State.JUMPING):
		return
	if fighter.on_ground and input.is_held(Intent.Command.EVADE):
		var platform: int = SideBodyResolver.supporting_platform(self, fighter, true)
		if platform >= 0:
			dropped_platform[fighter.index] = platform
			fighter.on_ground = false
			fighter.jumps_used = 1
			input.pressed &= ~(Intent.Command.JUMP | Intent.Command.EVADE)
			ActionStarter.consume(fighter)
			change_state(fighter, FighterState.State.JUMPING)
			if fighter == player:
				platform_drops += 1
			return
	_wall_jump(fighter, input)


func _face_input(fighter: FighterState, direction: int) -> void:
	if direction != 0:
		fighter.facing = direction
	var target: FighterState = target_of(fighter)
	if target == null:
		return
	var offset: Vector2 = Vector2(target.x - fighter.x, target.y - fighter.y)
	var toward: int = int(signf(offset.x))
	if toward != 0 and offset.length_squared() <= settings.soft_lock_radius * settings.soft_lock_radius and (direction == 0 or direction == toward):
		fighter.facing = toward


func _wall_jump(fighter: FighterState, input: Intent) -> void:
	if fighter.on_ground or not fighter.character.wall_jump:
		return
	var wall: int = SideBodyResolver.wall_side(self, fighter)
	if wall == 0 or wall == fighter.last_wall:
		return
	fighter.last_wall = wall
	fighter.vx = -wall * config.wall_jump_speed * fighter.agility_multiplier
	fighter.vy = fighter.jump_velocity
	input.pressed &= ~Intent.Command.JUMP
	ActionStarter.consume(fighter)
	emit(CombatEvent.Type.JUMP, fighter.index, CombatEvent.NO_FIGHTER).amount = 3.0


func _integrate(fighter: FighterState) -> void:
	SINGULARITY.pull(self, fighter)
	SideBodyResolver.advance(self, fighter)


func land_on(fighter: FighterState, height: float) -> void:
	_land(fighter)
	fighter.y = height


func emit(type: CombatEvent.Type, source: int, target: int) -> CombatEvent:
	if type == CombatEvent.Type.ATTACK_STARTED and source >= 0 and source < actor_count:
		swing_contacts[source] = 0
	if event_count < events.size():
		return super.emit(type, source, target)
	event_overflows += 1
	_overflow_event.reset()
	_overflow_event.type = type
	_overflow_event.source = source
	_overflow_event.target = target
	return _overflow_event


func apply_damage(fighter: FighterState, amount: float, power_damage: bool = false) -> bool:
	var before: float = fighter.health
	var lethal: bool = super.apply_damage(fighter, amount, power_damage)
	if fighter == player:
		damage_taken += before - fighter.health
	return lethal


func kill(victim: FighterState, killer: FighterState, move: MoveData, power: PowerData = null, thrown: MoveData = null) -> void:
	if boss_engaged and (victim.index == 0 or victim.index == boss_index()) and victim != killer:
		super.kill(victim, killer, move, power, thrown)
		if cinematic_ko:
			cinematic_ticks = Ticks.from_seconds(cinematic_seconds())
		return
	victim.health = 0.0
	change_state(victim, FighterState.State.DEAD)
	var event: CombatEvent = emit(CombatEvent.Type.DEATH, killer.index, victim.index)
	event.move = move if thrown == null else thrown
	event.power = power
	event.position = Vector2(victim.x, victim.y + config.body_height * 0.5)


func _resolve_level() -> void:
	for index in actor_count:
		var fighter: FighterState = fighters[index]
		if fighter.is_alive() and fighter.y < level.world_bounds.position.y:
			if fighter == player:
				_fall()
			else:
				kill(fighter, player, null)
	if not player.is_alive():
		if cinematic_ticks == 0:
			_finish(false)
		return
	_reach_checkpoint()
	if level.loot_color.a > 0.0 and not collected:
		collected = Vector2(player.x, player.y).distance_squared_to(level.loot_position) <= settings.loot_radius * settings.loot_radius
	_collect_capsules()
	if tutorial != null and tutorial.step != SideTutorial.Step.EXIT:
		_restore_practice_target()
		return
	if level.exit_area.has_point(Vector2(player.x, player.y)) and (not level.needs_clear or living_enemies() == 0) and not objectives_open():
		_finish(true)
		if tutorial != null:
			tutorial.step = SideTutorial.Step.COMPLETE


func _restore_practice_target() -> void:
	var needed: SideEnemyData.Tactic = SideEnemyData.Tactic.BLADE
	if tutorial.step == SideTutorial.Step.SHOVE:
		needed = SideEnemyData.Tactic.SHIELD
	elif tutorial.step > SideTutorial.Step.HIT:
		needed = SideEnemyData.Tactic.SHOOTER
	for index in range(1, actor_count):
		var data: SideEnemyData = slot_data(index)
		if data.tactic == needed and not fighters[index].is_alive():
			_spawn(slot_template[index])
			return


func living_enemies() -> int:
	var count: int = 0
	for index in range(1, actor_count):
		count += int(fighters[index].is_alive() and slot_enemy[index] != NO_ENEMY)
	return count


func _reach_checkpoint() -> void:
	if not player.on_ground:
		return
	for index in range(checkpoint + 1, level.checkpoints.size()):
		var point: Vector2 = level.checkpoints[index]
		if point.distance_to(Vector2(player.x, player.y)) <= settings.checkpoint_radius:
			checkpoint = index
			player.health = player.max_health
			return


func _fall() -> void:
	pit_falls += 1
	var remaining: float = maxf(player.health - settings.pit_damage, 0.0)
	damage_taken += player.health - remaining
	if remaining <= 0.0 and not level.tutorial:
		kill(player, player, null)
		return
	var flow_before: float = player.flow
	var at: Vector2 = level.start_position if checkpoint == -1 else level.checkpoints[checkpoint]
	dropped_platform[0] = -1
	_place(player, at, level.start_facing)
	player.health = remaining if remaining > 0.0 else player.max_health
	player.flow = flow_before
	player.invulnerable_ticks = Ticks.from_seconds(settings.respawn_immunity_seconds)


func _finish(success: bool) -> void:
	completed = true
	won = success
	phase = Phase.OVER
	match_winner = 0 if success else NO_WINNER


func capture() -> Dictionary:
	var snapshot: Dictionary = super.capture()
	snapshot["side_dropped"] = dropped_platform.duplicate()
	snapshot["side_targets"] = target_indices.duplicate()
	snapshot["side_swings"] = swing_contacts.duplicate()
	snapshot["side_checkpoint"] = checkpoint
	snapshot["side_damage"] = damage_taken
	snapshot["side_falls"] = pit_falls
	snapshot["side_drops"] = platform_drops
	snapshot["side_collected"] = collected
	snapshot["side_boss_engaged"] = boss_engaged
	if tutorial != null:
		snapshot["side_tutorial"] = tutorial.step
	snapshot["side_completed"] = completed
	snapshot["side_won"] = won
	snapshot["hazard_groups_hit"] = hazard_groups_hit.duplicate(true)
	snapshot["side_section"] = section
	snapshot["side_slot_enemy"] = slot_enemy.duplicate()
	snapshot["side_spawned"] = enemy_spawned.duplicate()
	snapshot["side_section_done"] = section_done.duplicate()
	snapshot["side_device_on"] = device_on.duplicate()
	snapshot["side_device_struck"] = device_struck.duplicate()
	snapshot["side_device_health"] = device_health.duplicate()
	snapshot["side_objective_ticks"] = objective_ticks
	snapshot["side_objective_failed"] = objective_failed
	snapshot["side_overflows"] = event_overflows
	snapshot["side_aim"] = aim_ticks.duplicate()
	snapshot["side_capsules"] = capsules.duplicate()
	snapshot["side_grenades"] = grenade_armed.duplicate()
	return snapshot


func restore(snapshot: Dictionary) -> void:
	super.restore(snapshot)
	dropped_platform = snapshot["side_dropped"].duplicate()
	target_indices = snapshot["side_targets"].duplicate()
	swing_contacts = snapshot["side_swings"].duplicate()
	checkpoint = snapshot["side_checkpoint"]
	damage_taken = snapshot["side_damage"]
	pit_falls = snapshot["side_falls"]
	platform_drops = snapshot["side_drops"]
	collected = snapshot.get("side_collected", false)
	_set_boss_engaged(snapshot.get("side_boss_engaged", false))
	if tutorial != null:
		tutorial.step = snapshot["side_tutorial"]
	completed = snapshot["side_completed"]
	won = snapshot["side_won"]
	hazard_groups_hit.assign(snapshot["hazard_groups_hit"].duplicate(true))
	section = snapshot.get("side_section", 0)
	if snapshot.has("side_slot_enemy"):
		slot_enemy = snapshot["side_slot_enemy"].duplicate()
		enemy_spawned = snapshot["side_spawned"].duplicate()
		section_done = snapshot["side_section_done"].duplicate()
		device_on = snapshot["side_device_on"].duplicate()
		device_struck = snapshot["side_device_struck"].duplicate()
		device_health = snapshot["side_device_health"].duplicate()
		objective_ticks = snapshot["side_objective_ticks"]
		objective_failed = snapshot["side_objective_failed"]
		event_overflows = snapshot["side_overflows"]
		aim_ticks = snapshot["side_aim"].duplicate()
		capsules = snapshot["side_capsules"].duplicate()
		grenade_armed = snapshot["side_grenades"].duplicate()
	_rebuild_solids()
