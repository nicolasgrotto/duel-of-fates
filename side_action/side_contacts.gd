class_name SideContacts

var _attackers: PackedInt32Array
var _defenders: PackedInt32Array
var _moves: Array[MoveData] = []
var _count: int = 0


func _init(capacity: int) -> void:
	var pairs: int = 2 * (capacity - 1)
	_attackers.resize(pairs)
	_defenders.resize(pairs)
	_moves.resize(pairs)


func resolve(sim: SideSimulation) -> void:
	_resolve_clashes(sim)
	_collect_hits(sim)
	_apply_hits(sim)
	_advance_projectiles(sim)
	_advance_hazards(sim)


func _resolve_clashes(sim: SideSimulation) -> void:
	var player: FighterState = sim.player
	for index in range(1, sim.actor_count):
		var enemy: FighterState = sim.fighters[index]
		if not sim.combatant_active(index) or not ClashResolver._blades_meet(sim, player, enemy):
			continue
		if player.move.is_technique() and enemy.move.is_technique():
			ClashResolver._technique_clash(sim, player, enemy)
		elif sim.boss_engaged and index == SideSimulation.BOSS_INDEX and index == sim.boss_index() and ClashResolver._can_lock(sim, player, enemy, CombatGeometry.gap(sim.config, player, enemy)):
			BladeLockResolver.start(sim, player, enemy)
		elif player.move.is_heavy() or enemy.move.is_heavy():
			ClashResolver._heavy_clash(sim, player, enemy)
		else:
			ClashResolver._light_clash(sim, player, enemy)


func _collect_hits(sim: SideSimulation) -> void:
	_count = 0
	for source in sim.actor_count:
		var attacker: FighterState = sim.fighters[source]
		var previous: bool = attacker.move_hit_done
		if not sim.combatant_active(source) or not attacker.is_active() or (previous and sim.swing_contacts[source] == 0):
			continue
		attacker.move_hit_done = false
		for target in sim.actor_count:
			if not _opposed(source, target) or not sim.combatant_active(target) or (sim.swing_contacts[source] & (1 << target)) != 0:
				continue
			var defender: FighterState = sim.fighters[target]
			if not HitResolver._connects(sim, attacker, defender):
				continue
			var center: float = sim.config.body_height * 0.5
			var from: Vector2 = Vector2(attacker.x, attacker.y + center)
			var to: Vector2 = Vector2(defender.x, defender.y + center)
			if SideBodyResolver.blocks_projectile(sim, from, to, 0.0):
				continue
			_attackers[_count] = source
			_defenders[_count] = target
			_moves[_count] = attacker.move
			_count += 1
			sim.swing_contacts[source] |= 1 << target
		attacker.move_hit_done = previous


func _apply_hits(sim: SideSimulation) -> void:
	for index in _count:
		var attacker: FighterState = sim.fighters[_attackers[index]]
		var defender: FighterState = sim.fighters[_defenders[index]]
		var move: MoveData = _moves[index]
		if defender.is_alive():
			var old_move: MoveData = attacker.move
			var old_hit: bool = attacker.move_hit_done
			HitResolver._apply(sim, attacker, defender, move)
			if old_move != move and attacker.move == old_move:
				attacker.move_hit_done = old_hit
		_moves[index] = null


func _advance_projectiles(sim: SideSimulation) -> void:
	for projectile in sim.projectiles:
		if not projectile.active:
			continue
		var owner: FighterState = sim.fighters[projectile.owner]
		var from: Vector2 = Vector2(projectile.x, projectile.y)
		ProjectileSystem._move(sim, projectile, owner)
		if not projectile.active:
			continue
		if SideBodyResolver.blocks_projectile(sim, from, Vector2(projectile.x, projectile.y), projectile.size):
			ProjectileSystem._end(sim, projectile)
			continue
		if projectile.hit_done or projectile.evaded:
			continue
		var target: FighterState = _projectile_target(sim, projectile, from)
		if target != null:
			_impact_projectile(sim, projectile, owner, target, from.x)


func _projectile_target(sim: SideSimulation, projectile: Projectile, from: Vector2) -> FighterState:
	var best: FighterState = null
	var nearest: float = INF
	for index in sim.actor_count:
		if not _opposed(projectile.owner, index):
			continue
		var defender: FighterState = sim.fighters[index]
		if not sim.combatant_active(index) or not ProjectileSystem._touches(sim, projectile, defender):
			continue
		var distance: float = absf(defender.x - from.x)
		if distance < nearest:
			best = defender
			nearest = distance
	return best


func _impact_projectile(sim: SideSimulation, projectile: Projectile, owner: FighterState, target: FighterState, previous_x: float) -> void:
	var back: bool = (previous_x - target.x) * target.facing < 0.0
	if projectile.kind == Projectile.Kind.BOLT and back and _back_reflect(sim, projectile, owner, target):
		return
	var event_start: int = sim.event_count
	ProjectileSystem._collide(sim, projectile, owner, target)
	for index in range(event_start, sim.event_count):
		var event: CombatEvent = sim.events[index]
		if event.type == CombatEvent.Type.PROJECTILE_REFLECTED:
			event.target = owner.index
		elif event.type == CombatEvent.Type.BOLT_REFLECTED:
			event.from_front = not back


func _back_reflect(sim: SideSimulation, projectile: Projectile, owner: FighterState, target: FighterState) -> bool:
	if target.state != FighterState.State.BLOCKING or target.parry_ticks == FighterState.NO_PARRY or target.is_invulnerable() or target.arsenal_count > 0:
		return false
	var perfect: bool = target.parry_ticks < target.perfect_parry_ticks
	var emitter: FighterState = owner
	if perfect and projectile.shooter >= 0 and projectile.shooter < sim.actor_count and _opposed(projectile.shooter, target.index):
		emitter = sim.fighters[projectile.shooter]
	var event_index: int = sim.event_count
	BoltResolver._reflect(sim, projectile, emitter, target, perfect)
	if sim.event_count > event_index:
		sim.events[event_index].from_front = false
	return true


func _advance_hazards(sim: SideSimulation) -> void:
	for hazard in sim.hazards:
		if not hazard.active:
			continue
		hazard.delay_ticks -= 1
		if hazard.delay_ticks > 0:
			continue
		hazard.active = false
		var owner: FighterState = sim.fighters[hazard.owner]
		if hazard.kind == Hazard.Kind.EXTRACTION and not owner.is_alive():
			continue
		var event: CombatEvent = sim.emit(CombatEvent.Type.HAZARD_TRIGGERED, owner.index, CombatEvent.NO_FIGHTER)
		event.power = hazard.power
		event.position = Vector2(hazard.x, 0.0)
		event.amount = hazard.kind
		if hazard.kind == Hazard.Kind.EXTRACTION:
			owner.singularity_mass += 1
		if hazard.kind == Hazard.Kind.BOLT and hazard.power.opens_fissures(hazard.flow_level):
			PowerEffects.bolt_fissures(sim, owner, hazard.x, hazard.power)
		for index in sim.actor_count:
			if not _opposed(owner.index, index):
				continue
			var defender: FighterState = sim.fighters[index]
			if sim.combatant_active(index) and absf(defender.x - hazard.x) <= hazard.half_width + sim.config.body_width * 0.5 and not sim.hazard_group_hit(hazard.group, index):
				_hazard_hit(sim, hazard, owner, defender)


func _hazard_hit(sim: SideSimulation, hazard: Hazard, owner: FighterState, defender: FighterState) -> void:
	var impact: PowerImpact = sim.impact
	impact.reset(hazard.power, owner)
	impact.source_x = hazard.x
	impact.flow_level = hazard.flow_level
	impact.damage = hazard.damage
	impact.grounded_only = hazard.power == sim.settings.grenade_power
	match hazard.kind:
		Hazard.Kind.EXTRACTION:
			impact.grounded_only = true
			impact.ignore_barrier = true
			impact.ignore_absorption = true
			impact.allow_finisher = false
		Hazard.Kind.FRACTURE:
			impact.grounded_only = true
			impact.ignore_guard = true
			impact.ignore_absorption = true
			impact.ignore_barrier = true
			impact.ignore_invulnerability = true
			impact.stagger = HazardSystem.FRACTURE_STAGGER
		Hazard.Kind.BOLT:
			impact.ignore_guard = true
			impact.ignore_absorption = true
			impact.hold = HazardSystem.BOLT_HOLD
		Hazard.Kind.ROCK_DROP:
			impact.push = hazard.power.strength
			impact.stagger = HazardSystem.ROCK_STAGGER
	var result: PowerHit.Result = PowerHit.resolve(sim, owner, defender, hazard.power, impact)
	if result != PowerHit.Result.MISSED:
		sim.mark_hazard_group(hazard.group, defender.index)
	if result == PowerHit.Result.HIT and hazard.kind == Hazard.Kind.EXTRACTION and defender.is_alive():
		sim.change_state(defender, FighterState.State.HELD)
		defender.held_ticks = Ticks.from_seconds(hazard.power.extraction_hold)
		defender.on_ground = false
		defender.vy = hazard.power.extraction_lift


static func _opposed(first: int, second: int) -> bool:
	return (first == 0) != (second == 0)
