class_name BlasterOpsMissionState
extends InfiltrationMissionState

enum AllyOrder { FOLLOW, HOLD, GUARD }
enum StepSkip { NONE, ALREADY_DONE, NO_POWERS, ALLY_LOST, TARGET_GONE, UNSET }
enum OfferBlock { NONE, LIMIT, SUPPLIES, NO_BLASTER, NO_RESERVE, NO_ALLIES, FULL_HEALTH }

const EVENT_ACTIONS: Dictionary = {
	InfiltrationEvent.Type.SHOT_FIRED: BlasterOpsStageData.Action.FIRE,
	InfiltrationEvent.Type.SWING_STARTED: BlasterOpsStageData.Action.CUT,
	InfiltrationEvent.Type.BOLT_BLOCKED: BlasterOpsStageData.Action.PARRY,
	InfiltrationEvent.Type.BOLT_REFLECTED: BlasterOpsStageData.Action.PARRY,
	InfiltrationEvent.Type.DODGED: BlasterOpsStageData.Action.DODGE,
	InfiltrationEvent.Type.POWER_RELEASED: BlasterOpsStageData.Action.POWER,
	InfiltrationEvent.Type.WEAPON_SWITCHED: BlasterOpsStageData.Action.SWITCH,
	InfiltrationEvent.Type.BARRIER_PLACED: BlasterOpsStageData.Action.DEPLOY,
	InfiltrationEvent.Type.TAKEDOWN_LANDED: BlasterOpsStageData.Action.TAKEDOWN,
	InfiltrationEvent.Type.PANEL_DISABLED: BlasterOpsStageData.Action.PANEL,
	InfiltrationEvent.Type.PRISONER_RECRUITED: BlasterOpsStageData.Action.RECRUIT,
}

var definition: BlasterOpsMissionData
var wave_index: int = -1
var intermission_ticks: int = 0
var waves_finished: bool = false
var phase_index: int = 0
var phase_health: float = 0.0
var damage_taken: float = 0.0
var attempts: int = 0
var hits: int = 0
var barriers_placed: int = 0
var barrier_charges: int = 0
var heavy_barrier_charges: int = 0
var last_hit_swing: int = -1
var repair_ticks: int = 0
var supplies: int = 0
var offer_counts: PackedInt32Array = []
var heat_scale: float = 1.0
var damage_scale: float = 1.0
var ally_scale: float = 1.0
var stage_index: int = -1
var stage_ticks: int = 0
var hold_ticks: int = 0
var wave_gap_ticks: int = 0
var ally_order: int = AllyOrder.FOLLOW
var ally_anchor: Vector2 = Vector2.ZERO
var action_progress: int = 0
var performed_actions: int = 0
var skipped_steps: PackedInt32Array = []
var skipped_reasons: PackedInt32Array = []
var _reported_stuck_stage: int = -1


func _init(mission_data: BlasterOpsMissionData) -> void:
	super(mission_data)
	definition = mission_data
	intermission_ticks = Ticks.from_seconds(definition.intermission_seconds)
	barrier_charges = definition.barrier_charges
	heavy_barrier_charges = definition.heavy_barrier_charges
	supplies = definition.starting_supplies
	offer_counts.resize(BlasterOpsTraining.SUPPLY_OFFERS.size())


func has_supplies() -> bool:
	return not definition.supply_terminals.is_empty()


func earn_supplies(amount: int) -> void:
	if has_supplies():
		supplies += amount


func nearby_terminal(sim: BlasterOpsSimulation) -> int:
	for index in definition.supply_terminals.size():
		if _reachable(sim, definition.supply_terminals[index]):
			return index
	return -1


func offer_available(sim: BlasterOpsSimulation, index: int) -> bool:
	var block: OfferBlock = offer_block(sim, index)
	return block == OfferBlock.NONE or block == OfferBlock.SUPPLIES


func offer_block(sim: BlasterOpsSimulation, index: int) -> OfferBlock:
	var offer: BlasterOpsSupplyOffer = BlasterOpsTraining.SUPPLY_OFFERS[index]
	if offer.limit > 0 and offer_counts[index] >= offer.limit:
		return OfferBlock.LIMIT
	match offer.kind:
		BlasterOpsSupplyOffer.Kind.COOLANT:
			if sim.loadout.blaster == null:
				return OfferBlock.NO_BLASTER
		BlasterOpsSupplyOffer.Kind.REINFORCEMENT:
			if _next_reserve() < 0:
				return OfferBlock.NO_RESERVE
		BlasterOpsSupplyOffer.Kind.ALLY_UPGRADE:
			if not _has_allies(sim):
				return OfferBlock.NO_ALLIES
		BlasterOpsSupplyOffer.Kind.HEAL:
			if sim.player.health >= sim.operations.health:
				return OfferBlock.FULL_HEALTH
	return OfferBlock.SUPPLIES if supplies < offer.cost else OfferBlock.NONE


func living_allies(sim: BlasterOpsSimulation) -> int:
	var count: int = 0
	for index in sim.prisoners.size():
		if index != definition.protected_index and sim.prisoners[index].health > 0.0 and recruited[index] != 0 and extracted[index] == 0:
			count += 1
	return count


func purchase(sim: BlasterOpsSimulation, index: int) -> bool:
	if index < 0 or index >= BlasterOpsTraining.SUPPLY_OFFERS.size() or nearby_terminal(sim) < 0 or not offer_available(sim, index):
		return false
	var offer: BlasterOpsSupplyOffer = BlasterOpsTraining.SUPPLY_OFFERS[index]
	if supplies < offer.cost:
		return false
	supplies -= offer.cost
	offer_counts[index] += 1
	note_action(BlasterOpsStageData.Action.BUY)
	match offer.kind:
		BlasterOpsSupplyOffer.Kind.HEAL:
			sim.player.health = minf(sim.player.health + offer.amount, sim.operations.health)
		BlasterOpsSupplyOffer.Kind.BARRIER:
			barrier_charges += int(offer.amount)
		BlasterOpsSupplyOffer.Kind.BULWARK:
			heavy_barrier_charges += int(offer.amount)
		BlasterOpsSupplyOffer.Kind.COOLANT:
			heat_scale *= offer.amount
		BlasterOpsSupplyOffer.Kind.COMBAT_TUNE:
			damage_scale *= offer.amount
		BlasterOpsSupplyOffer.Kind.REINFORCEMENT:
			call_reinforcement(sim, definition.supply_terminals[nearby_terminal(sim)] + Vector2.DOWN * sim.map.tile_size)
		BlasterOpsSupplyOffer.Kind.ALLY_UPGRADE:
			ally_scale *= offer.amount
			_restore_allies(sim)
	return true


func _next_reserve() -> int:
	for index in recruited.size():
		if definition.is_reserve(index) and recruited[index] == 0:
			return index
	return -1


func _has_allies(sim: BlasterOpsSimulation) -> bool:
	for index in recruited.size():
		if recruited[index] != 0 and index != definition.protected_index and sim.prisoners[index].health > 0.0:
			return true
	return false


func _restore_allies(sim: BlasterOpsSimulation) -> void:
	for index in recruited.size():
		if recruited[index] != 0 and sim.prisoners[index].health > 0.0:
			sim.prisoners[index].health = sim._ally_max_health(index)


func has_free_allies(sim: BlasterOpsSimulation) -> bool:
	return living_allies(sim) > 0


func guard_point(sim: BlasterOpsSimulation) -> Vector2:
	var protected: int = definition.protected_index
	if protected >= 0 and protected < sim.prisoners.size() and sim.prisoners[protected].health > 0.0 and recruited[protected] != 0:
		return sim.prisoners[protected].position
	for target in definition.defense_targets:
		if sim.targets[target].health > 0.0:
			return sim.targets[target].position
	var stage: BlasterOpsStageData = current_stage()
	if stage != null and stage.objective == BlasterOpsStageData.Objective.HOLD and stage.zone_radius > 0.0:
		return stage.zone
	return Vector2.INF


func set_ally_order(sim: BlasterOpsSimulation, order: int) -> void:
	if not has_free_allies(sim) or order < 0 or order >= AllyOrder.size():
		return
	if order == AllyOrder.GUARD and guard_point(sim) == Vector2.INF:
		return
	ally_order = order
	if ally_order == AllyOrder.HOLD:
		ally_anchor = sim.player.position
	note_action(BlasterOpsStageData.Action.ORDER)


func cycle_ally_order(sim: BlasterOpsSimulation) -> void:
	if not has_free_allies(sim):
		return
	ally_order = posmod(ally_order + 1, AllyOrder.size())
	if ally_order == AllyOrder.GUARD and guard_point(sim) == Vector2.INF:
		ally_order = AllyOrder.FOLLOW
	if ally_order == AllyOrder.HOLD:
		ally_anchor = sim.player.position
	note_action(BlasterOpsStageData.Action.ORDER)


func order_point(sim: BlasterOpsSimulation) -> Vector2:
	if waves_finished:
		return Vector2.INF
	match ally_order:
		AllyOrder.HOLD:
			return ally_anchor
		AllyOrder.GUARD:
			return guard_point(sim)
	return Vector2.INF


func can_deploy() -> bool:
	if barrier_charges + heavy_barrier_charges <= 0:
		return false
	return not definition.barrier_prep_only or intermission_ticks > 0


func setup(sim: BlasterOpsSimulation) -> void:
	if definition.protected_index >= 0:
		recruited[definition.protected_index] = 1
		sim.prisoners[definition.protected_index].health = definition.protected_health
	if definition.phase_target >= 0:
		phase_health = sim.target_data[definition.phase_target].health
		if not definition.phases.is_empty():
			sim.target_data[definition.phase_target] = definition.phases[0].enemy
	for index in sim.prisoners.size():
		var role: BlasterOpsAllyData = definition.ally_role(index)
		if role != null:
			sim.prisoners[index].health = role.health
		if definition.is_reserve(index):
			sim.prisoners[index].health = 0.0


func call_reinforcement(sim: BlasterOpsSimulation, point: Vector2) -> bool:
	for index in sim.prisoners.size():
		if definition.is_reserve(index) and recruited[index] == 0:
			var actor: InfiltrationActor = sim.prisoners[index]
			actor.position = point
			actor.previous = point
			var role: BlasterOpsAllyData = definition.ally_role(index)
			actor.health = role.health if role != null else sim.config.prisoner_health
			recruited[index] = 1
			sim.emit_mission_event(InfiltrationEvent.Type.PRISONER_RECRUITED, index, point)
			return true
	return false


func can_extract(index: int) -> bool:
	return waves_finished or (definition.stages.is_empty() and index == definition.protected_index)


func follower_speed(index: int, base: float) -> float:
	var role: BlasterOpsAllyData = definition.ally_role(index)
	return role.speed if role != null else base


func interact(sim: InfiltrationSimulation) -> void:
	if nearby_object(sim) >= 0:
		super.interact(sim)
	elif nearby_terminal(sim as BlasterOpsSimulation) >= 0:
		return
	elif can_deploy():
		(sim as BlasterOpsSimulation).deploy_barrier()


func advance(simulation: InfiltrationSimulation, escorts: Array[InfiltrationIntent]) -> void:
	var sim: BlasterOpsSimulation = simulation as BlasterOpsSimulation
	if definition.protected_index >= 0 and sim.prisoners[definition.protected_index].health <= 0.0:
		_finish(sim, Outcome.PRISONER_DOWN)
		return
	if sim.player.health <= 0.0:
		_finish(sim, Outcome.PLAYER_DOWN)
		return
	_advance_phases(sim)
	_advance_waves(sim)
	super.advance(sim, escorts)


func _advance_phases(sim: BlasterOpsSimulation) -> void:
	if definition.phase_target < 0 or definition.phases.is_empty():
		return
	var actor: BlasterOpsActor = sim.targets[definition.phase_target] as BlasterOpsActor
	if actor.health <= 0.0 or not actor.spawned:
		return
	while phase_index + 1 < definition.phases.size() and actor.health <= phase_health * definition.phases[phase_index + 1].health_ratio:
		phase_index += 1
		sim.target_data[definition.phase_target] = definition.phases[phase_index].enemy
		actor.telegraph_ticks = -1
		actor.burst_left = 0
		actor.fire_ticks = 0
		sim._emit(InfiltrationEvent.Type.PHASE_CHANGED, definition.phase_target + 1, phase_index, actor.position)
		var summon: int = definition.phases[phase_index].summon_wave
		if summon > wave_index and summon < definition.waves.size():
			_start_wave(sim, summon)


func current_stage() -> BlasterOpsStageData:
	if stage_index < 0 or stage_index >= definition.stages.size() or waves_finished:
		return null
	return definition.stages[stage_index]


func note_action(action: BlasterOpsStageData.Action) -> void:
	performed_actions |= 1 << action
	var stage: BlasterOpsStageData = current_stage()
	if stage != null and stage.objective == BlasterOpsStageData.Objective.ACTION and stage.action == action:
		action_progress += 1


func _count_actions(sim: BlasterOpsSimulation) -> void:
	var player: InfiltrationActor = sim.player
	if player.velocity.length_squared() > 0.0:
		note_action(BlasterOpsStageData.Action.MOVE)
		if player.locomotion == InfiltrationActor.Locomotion.RUN:
			note_action(BlasterOpsStageData.Action.RUN)
		elif player.locomotion == InfiltrationActor.Locomotion.SNEAK:
			note_action(BlasterOpsStageData.Action.SNEAK)
	if player.guard:
		note_action(BlasterOpsStageData.Action.GUARD)
	for index in sim.event_count:
		var event: InfiltrationEvent = sim.events[index]
		var defended: bool = event.type == InfiltrationEvent.Type.BOLT_BLOCKED or event.type == InfiltrationEvent.Type.BOLT_REFLECTED
		if EVENT_ACTIONS.has(event.type) and (event.source == 0 or defended):
			note_action(EVENT_ACTIONS[event.type])


func _action_stage_done(sim: BlasterOpsSimulation, stage: BlasterOpsStageData) -> bool:
	if action_progress >= stage.action_count:
		return true
	if not definition.tutorial:
		return false
	var reason: StepSkip = _step_skip_reason(sim, stage)
	if reason == StepSkip.NONE:
		return false
	_record_skip(reason)
	return true


func _step_skip_reason(sim: BlasterOpsSimulation, stage: BlasterOpsStageData) -> StepSkip:
	var done_before: bool = (performed_actions & (1 << stage.action)) != 0
	match stage.action:
		BlasterOpsStageData.Action.POWER:
			if sim.loadout.slot_count() == 0:
				return StepSkip.NO_POWERS
		BlasterOpsStageData.Action.DEPLOY:
			if barrier_charges + heavy_barrier_charges <= 0:
				return _spent_resource_reason(sim, done_before)
		BlasterOpsStageData.Action.BUY:
			if not _any_offer_buyable(sim):
				return _spent_resource_reason(sim, done_before)
		BlasterOpsStageData.Action.PANEL:
			if _all_panels_disabled(sim):
				return _spent_resource_reason(sim, done_before)
		BlasterOpsStageData.Action.RECRUIT:
			if not _has_ally_to_free(sim):
				return StepSkip.ALREADY_DONE if done_before else StepSkip.ALLY_LOST
		BlasterOpsStageData.Action.ORDER:
			if not has_free_allies(sim) and not _has_ally_to_free(sim):
				return StepSkip.ALLY_LOST
	return _target_skip_reason(sim, stage)


func _target_skip_reason(sim: BlasterOpsSimulation, stage: BlasterOpsStageData) -> StepSkip:
	if stage.targets.is_empty():
		return StepSkip.NONE
	for target in stage.targets:
		if sim.targets[target].health > 0.0 or not sim.targets[target].spawned:
			return StepSkip.NONE
	return StepSkip.TARGET_GONE


func _spent_resource_reason(_sim: BlasterOpsSimulation, done_before: bool) -> StepSkip:
	if done_before:
		return StepSkip.ALREADY_DONE
	if _reported_stuck_stage != stage_index:
		_reported_stuck_stage = stage_index
		push_warning("Tutorial data error in %s: step %d cannot be done and was never done." % [data.id, stage_index + 1])
	return StepSkip.NONE


func _any_offer_buyable(sim: BlasterOpsSimulation) -> bool:
	for index in BlasterOpsTraining.SUPPLY_OFFERS.size():
		if offer_block(sim, index) == OfferBlock.NONE:
			return true
	return false


func _all_panels_disabled(sim: BlasterOpsSimulation) -> bool:
	for panel in sim.panels:
		if not panel.disabled:
			return false
	return true


func _has_ally_to_free(sim: BlasterOpsSimulation) -> bool:
	for index in sim.prisoners.size():
		if recruited[index] == 0 and sim.prisoners[index].health > 0.0 and not definition.is_reserve(index):
			return true
	return false


func _record_skip(reason: StepSkip) -> void:
	skipped_steps.append(stage_index)
	skipped_reasons.append(reason)
	if reason == StepSkip.ALLY_LOST or reason == StepSkip.TARGET_GONE:
		push_warning("Tutorial %s: step %d completed without its action: %s." % [data.id, stage_index + 1, StepSkip.keys()[reason]])


func skip_report() -> String:
	var parts: PackedStringArray = []
	for index in skipped_steps.size():
		parts.append("%d:%s" % [skipped_steps[index] + 1, StepSkip.keys()[skipped_reasons[index]]])
	return ", ".join(parts)


func _action_point(sim: BlasterOpsSimulation, stage: BlasterOpsStageData) -> Vector2:
	if stage.zone_radius > 0.0:
		return stage.zone
	match stage.action:
		BlasterOpsStageData.Action.PANEL:
			for index in sim.panels.size():
				if not sim.panels[index].disabled:
					return sim.map.panels[index].position
		BlasterOpsStageData.Action.RECRUIT:
			for index in sim.prisoners.size():
				if recruited[index] == 0 and sim.prisoners[index].health > 0.0 and not definition.is_reserve(index):
					return sim.prisoners[index].position
		BlasterOpsStageData.Action.BUY:
			if has_supplies():
				return definition.supply_terminals[0]
	for target in stage.targets:
		if sim.targets[target].spawned and sim.targets[target].health > 0.0:
			return sim.targets[target].position
	return Vector2.INF


func objective_point(sim: BlasterOpsSimulation) -> Vector2:
	var stage: BlasterOpsStageData = current_stage()
	if stage == null:
		return data.extraction
	match stage.objective:
		BlasterOpsStageData.Objective.ACTION:
			return _action_point(sim, stage)
		BlasterOpsStageData.Objective.HOLD, BlasterOpsStageData.Objective.REACH, BlasterOpsStageData.Objective.ESCORT:
			if stage.zone_radius > 0.0:
				return stage.zone
		BlasterOpsStageData.Objective.INTERACT:
			for terminal in stage.terminals:
				if copied[terminal] == 0:
					return data.terminals[terminal]
		BlasterOpsStageData.Objective.DESTROY:
			var nearest: float = INF
			var point: Vector2 = Vector2.INF
			for target in stage.targets:
				var actor: InfiltrationActor = sim.targets[target]
				if actor.spawned and actor.health > 0.0 and actor.position.distance_squared_to(sim.player.position) < nearest:
					nearest = actor.position.distance_squared_to(sim.player.position)
					point = actor.position
			if point != Vector2.INF:
				return point
	return Vector2.INF


func escort_goal() -> Vector2:
	if definition.stages.is_empty():
		return data.extraction
	var stage: BlasterOpsStageData = current_stage()
	if stage != null and stage.objective == BlasterOpsStageData.Objective.ESCORT:
		return stage.zone
	return data.extraction if waves_finished else Vector2.INF


func _advance_stages(sim: BlasterOpsSimulation) -> void:
	if waves_finished:
		return
	if stage_index < 0:
		_enter_stage(0)
		intermission_ticks = maxi(intermission_ticks, Ticks.from_seconds(definition.intermission_seconds))
	var stage: BlasterOpsStageData = definition.stages[stage_index]
	if definition.tutorial:
		_count_actions(sim)
	if intermission_ticks > 0:
		intermission_ticks -= 1
		if intermission_ticks == 0 and stage.first_wave >= 0:
			_start_wave(sim, stage.first_wave)
			wave_gap_ticks = Ticks.from_seconds(stage.wave_gap_seconds)
		return
	stage_ticks += 1
	_spawn_pending(sim)
	_advance_stage_waves(sim, stage)
	if _stage_done(sim, stage):
		_complete_stage(sim, stage)


func _advance_stage_waves(sim: BlasterOpsSimulation, stage: BlasterOpsStageData) -> void:
	if wave_index >= stage.last_wave or stage.last_wave < 0:
		return
	wave_gap_ticks = maxi(wave_gap_ticks - 1, 0)
	var ready: bool = stage.wave_gap_seconds > 0.0 and wave_gap_ticks == 0
	if ready or (_wave_spawned(sim) and enemies_left(sim) == 0):
		_start_wave(sim, wave_index + 1)
		wave_gap_ticks = Ticks.from_seconds(stage.wave_gap_seconds)


func _stage_cleared(sim: BlasterOpsSimulation, stage: BlasterOpsStageData) -> bool:
	return wave_index >= stage.last_wave and _wave_spawned(sim) and enemies_left(sim) == 0


func _stage_done(sim: BlasterOpsSimulation, stage: BlasterOpsStageData) -> bool:
	if stage.requires_clear and not _stage_cleared(sim, stage):
		return false
	match stage.objective:
		BlasterOpsStageData.Objective.ACTION:
			return _action_stage_done(sim, stage)
		BlasterOpsStageData.Objective.DESTROY:
			for target in stage.targets:
				if not sim.targets[target].spawned or sim.targets[target].health > 0.0:
					return false
			return true
		BlasterOpsStageData.Objective.HOLD:
			if stage.zone_radius <= 0.0 or sim.player.position.distance_to(stage.zone) <= stage.zone_radius:
				hold_ticks += 1
			return hold_ticks >= Ticks.from_seconds(stage.hold_seconds)
		BlasterOpsStageData.Objective.REACH:
			return sim.player.position.distance_to(stage.zone) <= stage.zone_radius
		BlasterOpsStageData.Objective.INTERACT:
			for terminal in stage.terminals:
				if copied[terminal] == 0:
					return false
			return true
		BlasterOpsStageData.Objective.ESCORT:
			return sim.prisoners[definition.protected_index].position.distance_to(stage.zone) <= stage.zone_radius
		BlasterOpsStageData.Objective.BOSS:
			return sim.targets[definition.phase_target].spawned and sim.targets[definition.phase_target].health <= 0.0
	return _stage_cleared(sim, stage)


func _complete_stage(sim: BlasterOpsSimulation, stage: BlasterOpsStageData) -> void:
	for cover in stage.opens_covers:
		sim.open_door(cover)
	earn_supplies(stage.supply_reward)
	sim.player.health = minf(sim.player.health + stage.repair_on_complete, sim.operations.health)
	sim._emit(InfiltrationEvent.Type.STAGE_COMPLETED, 0, stage_index, sim.player.position)
	if stage_index + 1 >= definition.stages.size():
		stage_index = definition.stages.size()
		waves_finished = true
		sim._emit(InfiltrationEvent.Type.EXTRACTION_OPENED, 0, -1, data.extraction)
	else:
		_enter_stage(stage_index + 1)


func _enter_stage(index: int) -> void:
	stage_index = index
	stage_ticks = 0
	hold_ticks = 0
	action_progress = 0
	intermission_ticks = maxi(Ticks.from_seconds(definition.stages[index].prep_seconds), 1)


func _advance_waves(sim: BlasterOpsSimulation) -> void:
	if waves_finished:
		return
	if not definition.stages.is_empty():
		_advance_stages(sim)
		return
	if definition.kind == BlasterOpsMissionData.Kind.HOLD_OUT and wave_index == 0 and sim.tick >= Ticks.from_seconds(definition.hold_seconds):
		_start_wave(sim, 1)
	if intermission_ticks > 0:
		intermission_ticks -= 1
		if intermission_ticks == 0:
			_start_wave(sim, wave_index + 1)
		return
	if wave_index < 0:
		_start_wave(sim, 0)
	_spawn_pending(sim)
	if not _wave_spawned(sim) or enemies_left(sim) > 0:
		return
	if wave_index + 1 == definition.waves.size():
		waves_finished = true
		sim._emit(InfiltrationEvent.Type.EXTRACTION_OPENED, 0, -1, data.extraction)
	elif definition.kind != BlasterOpsMissionData.Kind.HOLD_OUT:
		intermission_ticks = Ticks.from_seconds(definition.intermission_seconds)


func _start_wave(sim: BlasterOpsSimulation, index: int) -> void:
	if index > 0:
		earn_supplies(definition.supply_per_wave)
	wave_index = index
	intermission_ticks = 0
	sim._emit(InfiltrationEvent.Type.WAVE_STARTED, 0, index, sim.player.position)
	_spawn_pending(sim)


func _spawn_pending(sim: BlasterOpsSimulation) -> void:
	var active: int = enemies_left(sim)
	for wave in range(wave_index + 1):
		for index in definition.waves[wave].indices:
			var actor: InfiltrationActor = sim.targets[index]
			if actor.spawned or not sim._spawn_clear(actor.position):
				continue
			if active >= sim.operations.max_active_enemies:
				return
			active += 1
			actor.spawned = true
			actor.health = definition.phases[0].enemy.health if index == definition.phase_target and not definition.phases.is_empty() else sim.target_data[index].health
			InfiltrationPerception.alert(sim, index, sim.player.position)
			sim._emit(InfiltrationEvent.Type.REINFORCEMENT_ARRIVED, index + 1, -1, actor.position)


func _wave_spawned(sim: BlasterOpsSimulation) -> bool:
	for wave in range(wave_index + 1):
		for index in definition.waves[wave].indices:
			if not sim.targets[index].spawned:
				return false
	return true


func enemies_left(sim: InfiltrationSimulation) -> int:
	var count: int = 0
	for actor in sim.targets:
		count += int(actor.spawned and actor.health > 0.0)
	return count


func goal_done(sim: InfiltrationSimulation) -> bool:
	if not definition.stages.is_empty():
		return waves_finished
	if definition.kind == BlasterOpsMissionData.Kind.HOLD_OUT:
		return sim.tick >= Ticks.from_seconds(definition.hold_seconds)
	if definition.kind == BlasterOpsMissionData.Kind.ESCORT:
		return extracted[definition.protected_index] != 0
	for index in definition.defense_targets:
		if sim.targets[index].health > 0.0 or not sim.targets[index].spawned:
			return false
	return waves_finished


func completed_objectives(sim: InfiltrationSimulation) -> int:
	if not definition.stages.is_empty():
		return maxi(stage_index, 0)
	return int(goal_done(sim)) + int(waves_finished)


func _followers_arrived(_sim: InfiltrationSimulation) -> bool:
	return true


func bonuses(tick: int) -> int:
	return (1 if tick <= Ticks.from_seconds(data.bonus_seconds) else 0) | (2 if damage_taken <= definition.damage_bonus else 0) | (4 if attempts > 0 and float(hits) / attempts >= definition.accuracy_bonus else 0)


func bonus_objective(sim: InfiltrationSimulation) -> bool:
	if definition.protected_index >= 0:
		return sim.prisoners[definition.protected_index].health >= definition.protected_health * 0.5
	if not sim.prisoners.is_empty():
		for index in recruited.size():
			if definition.is_reserve(index):
				continue
			if recruited[index] == 0 or sim.prisoners[index].health <= 0.0:
				return false
		return true
	return goal_done(sim)


func capture() -> Dictionary:
	var snapshot: Dictionary = super.capture()
	snapshot["incursion"] = {"wave_index": wave_index, "intermission_ticks": intermission_ticks, "waves_finished": waves_finished, "phase_index": phase_index, "phase_health": phase_health, "damage_taken": damage_taken, "attempts": attempts, "hits": hits, "barriers_placed": barriers_placed, "barrier_charges": barrier_charges, "heavy_barrier_charges": heavy_barrier_charges, "last_hit_swing": last_hit_swing, "repair_ticks": repair_ticks, "supplies": supplies, "offer_counts": offer_counts.duplicate(), "heat_scale": heat_scale, "damage_scale": damage_scale, "ally_scale": ally_scale, "stage_index": stage_index, "stage_ticks": stage_ticks, "hold_ticks": hold_ticks, "wave_gap_ticks": wave_gap_ticks, "ally_order": ally_order, "ally_anchor": ally_anchor, "action_progress": action_progress, "performed_actions": performed_actions, "skipped_steps": skipped_steps.duplicate(), "skipped_reasons": skipped_reasons.duplicate()}
	return snapshot


func restore(snapshot: Dictionary) -> void:
	super.restore(snapshot)
	for key in snapshot.incursion:
		set(key, snapshot.incursion[key])
