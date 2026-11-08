class_name EndlessOpsRun
extends RefCounted

enum Phase { ROUTE, ROOM, UPGRADE, WON, LOST, EVENT }
enum Shape { OPEN, PILLARS, CROSS, CORNER, RING }

const CATALOG: EndlessOpsCatalog = preload("res://data/blaster_ops/roguelite/catalog.tres")
const FORMAT_VERSION: int = 2
const LAYOUT_SALT: int = 0x5EED
const SECRET_SALT: int = 0x5EC7

var seed_value: int
var tutorial: bool
var character_id: StringName = &"guardian"
var weapon_id: StringName = &""
var costume: int = 0
var blade: int = 0
var phase: Phase = Phase.ROUTE
var nodes: Array[Dictionary] = []
var modifiers: PackedInt32Array = []
var visited: PackedInt32Array = []
var levels: PackedInt32Array = []
var offers: PackedInt32Array = []
var health: float = BlasterOpsTraining.CONFIG.health
var ticks: int = 0
var elites: int = 0
var barriers: int = 0
var current: int = -1
var boss: int = 0
var event_offers: PackedInt32Array = []
var allies: Array[StringName] = []
var powers: Array[StringName] = []
var secret_upgrade: int = -1


func _init(run_seed: int = 1, guided: bool = false) -> void:
	seed_value = clampi(run_seed, 0, CATALOG.seed_limit)
	tutorial = guided
	levels.resize(CATALOG.upgrades.size())
	_generate()


func _generate() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var available: Array[int] = []
	for index in CATALOG.modifiers.size():
		available.append(index)
	for count in CATALOG.modifier_count:
		var pick: int = rng.randi_range(0, available.size() - 1)
		modifiers.append(available.pop_at(pick))
	for step in CATALOG.steps:
		for column in CATALOG.columns:
			var room: int = rng.randi_range(0, CATALOG.rooms.size() - 2)
			if step == 0:
				room = 0
			elif step == CATALOG.steps - 1:
				room = CATALOG.rooms.size() - 1
			if tutorial:
				room = CATALOG.tutorial_rooms[step]
			nodes.append({"step": step, "column": column, "room": room, "chunk": CATALOG.tutorial_chunks[step] if tutorial else rng.randi_range(0, CATALOG.chunks.size() - 1), "event": rng.randi_range(0, 2), "offer_seed": rng.randi()})
	_layout()


func _layout() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value ^ LAYOUT_SALT
	boss = rng.randi_range(0, maxi(CATALOG.bosses.size() - 1, 0))
	for node in nodes:
		node["shape"] = Shape.OPEN if tutorial or not CATALOG.shapes else rng.randi_range(0, Shape.size() - 1)
		node["wave_seed"] = rng.randi()
	var secrets: RandomNumberGenerator = RandomNumberGenerator.new()
	secrets.seed = seed_value ^ SECRET_SALT
	for node in nodes:
		var roll: float = secrets.randf()
		var variant: int = secrets.randi_range(EndlessOpsBuilder.Secret.DOOR, EndlessOpsBuilder.Secret.FALSE_WALL)
		node["secret_seed"] = secrets.randi()
		var kind: EndlessOpsRoom.Kind = CATALOG.rooms[node.room].kind
		node["secret"] = variant if not tutorial and kind in [EndlessOpsRoom.Kind.COMBAT, EndlessOpsRoom.Kind.ELITE] and roll < CATALOG.secret_chance else EndlessOpsBuilder.Secret.NONE


func reachable(index: int) -> bool:
	if phase != Phase.ROUTE or index < 0 or index >= nodes.size():
		return false
	var node: Dictionary = nodes[index]
	if node.step != visited.size() or (tutorial and node.column != 1):
		return false
	return visited.is_empty() or absi(node.column - nodes[visited[-1]].column) <= 1


func enter(index: int) -> bool:
	if not reachable(index):
		return false
	current = index
	phase = Phase.ROOM
	secret_upgrade = -1
	return true


func has_secret(index: int) -> bool:
	return index >= 0 and index < nodes.size() and int(nodes[index].get("secret", 0)) != EndlessOpsBuilder.Secret.NONE


func room() -> EndlessOpsRoom:
	return CATALOG.rooms[nodes[current].room]


func boss_data() -> EndlessOpsBoss:
	return null if tutorial or CATALOG.bosses.is_empty() else CATALOG.bosses[boss]


func event_choice(index: int) -> Dictionary:
	if index < 0 or index >= CATALOG.events.size():
		return {}
	var event: EndlessOpsEvent = CATALOG.events[index]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(nodes[maxi(current, 0)].offer_seed) + index
	var choice: Dictionary = {"event": index}
	match event.kind:
		EndlessOpsEvent.Kind.RECRUIT:
			if not event.allies.is_empty():
				choice["ally"] = event.allies[rng.randi_range(0, event.allies.size() - 1)].id
		EndlessOpsEvent.Kind.POWER:
			var pool: Array[BlasterOpsPowerData] = []
			for power in event.powers:
				if not power.power.id in powers and not _equips(power):
					pool.append(power)
			if not pool.is_empty():
				choice["power"] = pool[rng.randi_range(0, pool.size() - 1)].power.id
	return choice


func _equips(power: BlasterOpsPowerData) -> bool:
	var loadout: BlasterOpsLoadout = BlasterOpsTraining.mission_loadout(CharacterRoster.character(character_id), weapon_id)
	for slot in loadout.slot_count():
		if loadout.slot(slot) != null and loadout.slot(slot).power == power.power:
			return true
	return false


func event_available(index: int) -> bool:
	var event: EndlessOpsEvent = CATALOG.events[index]
	match event.kind:
		EndlessOpsEvent.Kind.RECRUIT:
			return allies.size() < CATALOG.max_allies and event_choice(index).has("ally")
		EndlessOpsEvent.Kind.POWER:
			return event_choice(index).has("power") and free_power_slots() > 0
		EndlessOpsEvent.Kind.BLOOD_PACT, EndlessOpsEvent.Kind.TRAINING:
			return not _eligible().is_empty()
	return true


func free_power_slots() -> int:
	var loadout: BlasterOpsLoadout = BlasterOpsTraining.mission_loadout(CharacterRoster.character(character_id), weapon_id)
	return BlasterOpsTraining.MAX_POWER_SLOTS - loadout.slot_count() - powers.size()


func choose_event(index: int) -> bool:
	if phase != Phase.EVENT or (index >= 0 and not index in event_offers):
		return false
	if index >= 0:
		_apply_choice(event_choice(index))
	event_offers.clear()
	if visited.size() == CATALOG.steps:
		phase = Phase.WON
	else:
		phase = Phase.UPGRADE
		_offer()
	return true


func _apply_choice(choice: Dictionary) -> void:
	var event: EndlessOpsEvent = CATALOG.events[choice.event]
	match event.kind:
		EndlessOpsEvent.Kind.RECRUIT:
			allies.append(choice.ally)
		EndlessOpsEvent.Kind.POWER:
			powers.append(choice.power)
		EndlessOpsEvent.Kind.BLOOD_PACT:
			health = maxf(health - event.amount, 1.0)
			_grant_random(event.levels)
		EndlessOpsEvent.Kind.DEPOT:
			barriers += int(event.amount)
		EndlessOpsEvent.Kind.SPRING:
			health = minf(health + event.amount, maximum_health())
		EndlessOpsEvent.Kind.TRAINING:
			_grant_random(event.levels)


func _grant_random(count: int) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(nodes[current].offer_seed) ^ LAYOUT_SALT
	for time in count:
		var pool: PackedInt32Array = _eligible()
		if pool.is_empty():
			return
		_grant(pool[rng.randi_range(0, pool.size() - 1)])


func _grant_secret() -> void:
	var pool: PackedInt32Array = _eligible()
	if pool.is_empty():
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(nodes[current].secret_seed)
	secret_upgrade = pool[rng.randi_range(0, pool.size() - 1)]
	_grant(secret_upgrade)


func _offer_events() -> void:
	event_offers.clear()
	var pool: PackedInt32Array = []
	for index in CATALOG.events.size():
		if event_available(index):
			pool.append(index)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(nodes[current].offer_seed) ^ (LAYOUT_SALT * 2)
	for count in mini(CATALOG.event_offer_count, pool.size()):
		var pick: int = rng.randi_range(0, pool.size() - 1)
		event_offers.append(pool[pick])
		pool.remove_at(pick)


func has_blaster() -> bool:
	return BlasterOpsTraining.mission_loadout(CharacterRoster.character(character_id), weapon_id).blaster != null


func upgrade_description(index: int) -> String:
	var upgrade: EndlessOpsUpgrade = CATALOG.upgrades[index]
	return upgrade.blade_description_key if not has_blaster() and upgrade.blade_description_key != "" else upgrade.description_key


func maximum_health() -> float:
	var maximum: float = BlasterOpsTraining.CONFIG.health
	for index in levels.size():
		if CATALOG.upgrades[index].property == &"health":
			maximum += CATALOG.upgrades[index].amount * levels[index]
	return maximum


func complete(sim: BlasterOpsSimulation) -> bool:
	if phase != Phase.ROOM or sim.mission == null or sim.mission.outcome == InfiltrationMissionState.Outcome.ACTIVE:
		return false
	ticks += sim.mission.finished_tick
	health = clampf(sim.player.health, 0.0, maximum_health())
	barriers = (sim.mission as BlasterOpsMissionState).barrier_charges
	if sim.mission.outcome != InfiltrationMissionState.Outcome.COMPLETED:
		phase = Phase.LOST
		return true
	visited.append(current)
	if room().kind == EndlessOpsRoom.Kind.ELITE:
		elites += 1
	if sim.state.secret_claimed:
		_grant_secret()
	health = minf(health + room().heal, maximum_health())
	_keep_allies(sim)
	if room().kind == EndlessOpsRoom.Kind.EVENT:
		if CATALOG.events.is_empty() or tutorial:
			_apply_event()
		else:
			_offer_events()
			if not event_offers.is_empty():
				phase = Phase.EVENT
				return true
	if visited.size() == CATALOG.steps:
		phase = Phase.WON
	else:
		phase = Phase.UPGRADE
		_offer()
	return true


func _keep_allies(sim: BlasterOpsSimulation) -> void:
	var kept: Array[StringName] = []
	for index in allies.size():
		if index < sim.prisoners.size() and sim.prisoners[index].health > 0.0:
			kept.append(allies[index])
	allies = kept


func _apply_event() -> void:
	match int(nodes[current].event):
		0:
			health = minf(health + CATALOG.event_heal, maximum_health())
		1:
			barriers += CATALOG.event_barriers
		2:
			var pool: PackedInt32Array = _eligible()
			if not pool.is_empty():
				var rng: RandomNumberGenerator = RandomNumberGenerator.new()
				rng.seed = nodes[current].offer_seed
				_grant(pool[rng.randi_range(0, pool.size() - 1)])


func _eligible() -> PackedInt32Array:
	var pool: PackedInt32Array = []
	for index in levels.size():
		if levels[index] < CATALOG.upgrades[index].limit:
			pool.append(index)
	return pool


func _offer() -> void:
	offers.clear()
	var pool: PackedInt32Array = _eligible()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = nodes[current].offer_seed
	for count in mini(CATALOG.offer_count, pool.size()):
		var pick: int = rng.randi_range(0, pool.size() - 1)
		offers.append(pool[pick])
		pool.remove_at(pick)


func _grant(index: int) -> bool:
	if index < 0 or index >= levels.size() or levels[index] >= CATALOG.upgrades[index].limit:
		return false
	levels[index] += 1
	if CATALOG.upgrades[index].property == &"health":
		health = minf(health + CATALOG.upgrades[index].amount, maximum_health())
	return true


func choose_upgrade(index: int) -> bool:
	if phase != Phase.UPGRADE or not index in offers or not _grant(index):
		return false
	offers.clear()
	phase = Phase.ROUTE
	return true


func abandon() -> void:
	if phase == Phase.ROOM:
		phase = Phase.LOST


func reward_indices() -> PackedInt32Array:
	var rewards: PackedInt32Array = []
	if tutorial:
		return rewards
	for index in CATALOG.rewards.size():
		var reward: EndlessOpsReward = CATALOG.rewards[index]
		if elites >= reward.elites and (not reward.victory or phase == Phase.WON):
			rewards.append(index)
	return rewards


func checkpoint() -> Dictionary:
	if tutorial or phase not in [Phase.ROUTE, Phase.UPGRADE]:
		return {}
	return {"version": FORMAT_VERSION, "seed": seed_value, "character": String(character_id), "weapon": String(weapon_id), "costume": costume, "blade": blade, "phase": phase, "visited": visited.duplicate(), "levels": levels.duplicate(), "health": health, "ticks": ticks, "elites": elites, "barriers": barriers, "current": current, "allies": _names(allies), "powers": _names(powers)}


static func _names(values: Array[StringName]) -> PackedStringArray:
	var names: PackedStringArray = []
	for value in values:
		names.append(String(value))
	return names


static func resume(value: Dictionary) -> EndlessOpsRun:
	if value.get("version", -1) != FORMAT_VERSION or value.get("phase", -1) not in [Phase.ROUTE, Phase.UPGRADE]:
		return null
	if typeof(value.get("seed")) != TYPE_INT or value.seed < 0 or value.seed > CATALOG.seed_limit:
		return null
	var run: EndlessOpsRun = EndlessOpsRun.new(value.seed)
	var saved_levels: Variant = value.get("levels")
	var path: Variant = value.get("visited")
	if typeof(saved_levels) != TYPE_PACKED_INT32_ARRAY or saved_levels.size() > run.levels.size() or typeof(path) != TYPE_PACKED_INT32_ARRAY or path.size() >= CATALOG.steps:
		return null
	for index in saved_levels.size():
		if saved_levels[index] < 0 or saved_levels[index] > CATALOG.upgrades[index].limit:
			return null
	for node in path:
		if not run.enter(node):
			return null
		run.visited.append(node)
		run.phase = Phase.ROUTE
	run.character_id = StringName(value.get("character", ""))
	if not run.character_id in CharacterRoster.IDS:
		return null
	run.weapon_id = StringName(value.get("weapon", ""))
	if run.weapon_id != &"" and BlasterOpsTraining.ARSENAL.weapon(run.weapon_id) == null:
		return null
	run.costume = int(value.get("costume", 0))
	run.blade = int(value.get("blade", 0))
	run.levels = saved_levels.duplicate()
	run.levels.resize(CATALOG.upgrades.size())
	run.phase = value.phase
	run.current = int(value.get("current", -1))
	if run.current != (-1 if path.is_empty() else path[-1]) or (run.phase == Phase.UPGRADE and path.is_empty()):
		return null
	run.health = float(value.get("health", 0.0))
	if not is_finite(run.health) or run.health <= 0.0 or run.health > run.maximum_health():
		return null
	run.ticks = maxi(int(value.get("ticks", 0)), 0)
	run.elites = maxi(int(value.get("elites", 0)), 0)
	run.barriers = maxi(int(value.get("barriers", 0)), 0)
	var saved_allies: Variant = value.get("allies", PackedStringArray())
	var saved_powers: Variant = value.get("powers", PackedStringArray())
	if typeof(saved_allies) != TYPE_PACKED_STRING_ARRAY or typeof(saved_powers) != TYPE_PACKED_STRING_ARRAY or saved_allies.size() > CATALOG.max_allies or saved_powers.size() > BlasterOpsTraining.MAX_POWER_SLOTS:
		return null
	for name in saved_allies:
		run.allies.append(StringName(name))
	for name in saved_powers:
		run.powers.append(StringName(name))
	if run.phase == Phase.UPGRADE:
		run._offer()
	return run
