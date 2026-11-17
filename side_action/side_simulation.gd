class_name SideSimulation
extends MatchSimulation

const CONFIG: SideConfig = preload("res://data/side/side_config.tres")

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
var _inputs: Array[Intent] = []
var _pair_inputs: Array[Intent] = [Intent.new(), Intent.new()]
var _contacts: SideContacts
var _overflow_event: CombatEvent = CombatEvent.new()


func _init(combat: CombatConfig, stage: SideLevelData, character: CharacterData, match_seed: int = 1, side_config: SideConfig = CONFIG) -> void:
	super(_world_config(combat, stage), _side_rules(), _cast(stage, character, side_config.actor_capacity), match_seed)
	level = stage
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
		if not player.is_alive() or not enemy.is_alive():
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
	round_tick += 1
	_update_targets()
	for index in actor_count:
		var fighter: FighterState = fighters[index]
		if not fighter.is_alive():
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
		if fighter.is_alive():
			_step_fighter(fighter, _inputs[index])
	for first in actor_count:
		for second in range(first + 1, actor_count):
			SideBodyResolver.separate(self, fighters[first], fighters[second])
	_contacts.resolve(self)
	SINGULARITY.step(self)
	if tutorial != null:
		tutorial.observe(self)
	_resolve_level()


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
		_finish(false)
		return
	_reach_checkpoint()
	if tutorial != null and tutorial.step != SideTutorial.Step.EXIT:
		_restore_practice_target()
		return
	if level.exit_area.has_point(Vector2(player.x, player.y)) and (not level.needs_clear or living_enemies() == 0):
		_finish(true)
		if tutorial != null:
			tutorial.step = SideTutorial.Step.COMPLETE


func _restore_practice_target() -> void:
	var index: int = 1 if tutorial.step <= SideTutorial.Step.HIT else actor_count - 1
	if index <= 0 or index >= actor_count or fighters[index].is_alive():
		return
	var data: SideEnemyData = level.enemies[index - 1]
	_place(fighters[index], data.spawn, data.facing)
	fighters[index].health = maxf(1.0, fighters[index].max_health * data.health_ratio)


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
	if tutorial != null:
		tutorial.step = snapshot["side_tutorial"]
	completed = snapshot["side_completed"]
	won = snapshot["side_won"]
	hazard_groups_hit.assign(snapshot["hazard_groups_hit"].duplicate(true))
