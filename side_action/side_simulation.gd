class_name SideSimulation
extends MatchSimulation

const CONFIG: SideConfig = preload("res://data/side/side_config.tres")
const BOSS_INDEX: int = 1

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
	assert(stage.enemies.size() + 1 <= capacity and capacity <= 32)
	var resolved: CharacterData = CharacterResolver.resolve(character)
	var cast: Array[CharacterData] = [resolved]
	for enemy in stage.enemies:
		cast.append(CharacterResolver.resolve(enemy.character))
	cast.append(resolved)
	return cast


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
	_place(player, level.start_position, level.start_facing)
	for index in range(1, actor_count):
		var data: SideEnemyData = level.enemies[index - 1]
		var enemy: FighterState = fighters[index]
		_place(enemy, data.spawn, data.facing)
		enemy.health = maxf(1.0, enemy.max_health * data.health_ratio)
	var inactive: FighterState = fighters[actor_count]
	inactive.reset_for_round(level.world_bounds.end.x + config.arena_width, -1)
	inactive.health = 0.0
	inactive.state = FighterState.State.DEAD
	for projectile in projectiles:
		projectile.active = false
	for hazard in hazards:
		hazard.active = false
	for index in hazard_groups_hit.size():
		hazard_groups_hit[index] = PackedInt32Array()
	hazard_group_counter = 0
	_update_targets()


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
		_prepare_movement(fighter, input)
		ActionStarter.update_buffer(self, fighter, input)
	for index in actor_count:
		var fighter: FighterState = fighters[index]
		if combatant_active(index):
			_step_fighter(fighter, _inputs[index])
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
	_resolve_level()


func combatant_active(index: int) -> bool:
	return fighters[index].is_alive() and (index != BOSS_INDEX or not level.boss_section.has_area() or boss_engaged)


func movement_bounds(fighter: FighterState) -> Rect2:
	var bounds: Rect2 = level.world_bounds
	if not level.boss_section.has_area() or fighter.index > BOSS_INDEX:
		return bounds
	if boss_engaged:
		return level.boss_section
	if fighter == player and _besides_boss_alive():
		bounds.size.x = level.boss_section.position.x - bounds.position.x
	return bounds


func gate_closed() -> bool:
	return level.boss_section.has_area() and (boss_engaged or _besides_boss_alive())


func _besides_boss_alive() -> bool:
	for index in range(BOSS_INDEX + 1, actor_count):
		if fighters[index].is_alive():
			return true
	return false


func _update_boss_section() -> void:
	if not level.boss_section.has_area():
		return
	var boss: FighterState = fighters[BOSS_INDEX]
	if boss_engaged:
		if not boss.is_alive():
			_set_boss_engaged(false)
	elif boss.is_alive() and player.x >= level.boss_section.position.x and not _besides_boss_alive():
		_set_boss_engaged(true)


func _set_boss_engaged(enabled: bool) -> void:
	boss_engaged = enabled
	rules.blade_lock = enabled
	rules.wounds = enabled
	rules.finishers = enabled
	if not enabled:
		BladePress.reset(self)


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
	if boss_engaged and victim.index <= BOSS_INDEX and victim != killer:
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
	if tutorial != null and tutorial.step != SideTutorial.Step.EXIT:
		_restore_practice_target()
		return
	if level.exit_area.has_point(Vector2(player.x, player.y)) and (not level.needs_clear or living_enemies() == 0):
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
		var data: SideEnemyData = level.enemies[index - 1]
		var actor: FighterState = fighters[index]
		if data.tactic == needed and not actor.is_alive():
			_place(actor, data.spawn, data.facing)
			actor.health = maxf(1.0, actor.max_health * data.health_ratio)
			return


func living_enemies() -> int:
	var count: int = 0
	for index in range(1, actor_count):
		count += int(fighters[index].is_alive())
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
