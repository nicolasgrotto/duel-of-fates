class_name SideMode
extends RefCounted

signal finished(result: SideResult)
signal exit_requested

const COMBAT: CombatConfig = preload("res://data/balance/combat_config.tres")
const LEVEL_LIST = preload("res://data/side/side_levels.tres")
const TUTORIAL: SideLevelData = preload("res://data/side/levels/tutorial.tres")

static var LEVELS: Array[SideLevelData] = LEVEL_LIST.levels

var data: SideLevelData
var character: CharacterData
var loadout: SideLoadout
var external: bool
var result: SideResult
var progress: SideProgress = SideProgress.new()
var simulation: SideSimulation
var save_error: Error = OK
var _exited: bool = false
var _checkpoint_index: int = -1
var _checkpoint_state: Dictionary = {}
var _resumed: bool = false


func _init(level: SideLevelData, fighter: CharacterData, equipment: SideLoadout, external_flow: bool = false) -> void:
	data = level
	character = fighter
	loadout = equipment.duplicate() as SideLoadout
	external = external_flow


func create_simulation(checkpoint_state: Dictionary = {}) -> SideSimulation:
	result = null
	save_error = OK
	_exited = false
	simulation = SideSimulation.new(COMBAT, data, character)
	simulation.rules.powers = loadout.powers_enabled
	if not loadout.powers_enabled:
		simulation.player.flow = 0.0
	if not loadout.powers.is_empty():
		simulation.player.equip_powers(loadout.powers)
	if loadout.flow_level > 0:
		simulation.player.set_flow_level(loadout.flow_level, simulation.config)
	_checkpoint_index = -1
	_checkpoint_state = checkpoint_state
	_resumed = not checkpoint_state.is_empty()
	if not checkpoint_state.is_empty():
		simulation.restore(checkpoint_state)
		_checkpoint_index = simulation.checkpoint
	return simulation


func remember_checkpoint(attempt: SideSimulation) -> void:
	if attempt == simulation and not attempt.completed and not attempt.level.tutorial and attempt.checkpoint > _checkpoint_index:
		_checkpoint_index = attempt.checkpoint
		_checkpoint_state = attempt.capture()


func finish(attempt: SideSimulation) -> void:
	if result != null or _exited or attempt != simulation or not attempt.completed:
		return
	result = SideResult.new()
	result.level_id = data.id
	result.won = attempt.won
	result.ticks = attempt.tick
	result.damage = attempt.damage_taken
	result.collected = attempt.collected
	result.resumed = _resumed
	result.objectives = attempt.objectives_done()
	result.objective_failed = attempt.objective_failed
	result.capsule_mask = SideProgress.capsule_mask(attempt.sections, attempt.capsules)
	result.capsule_full = SideProgress.capsule_mask(attempt.sections)
	result.sections_done = attempt.section_done.duplicate()
	result.previous_best = progress.best_time(data.id)
	if not result.won:
		result.checkpoint_state = _checkpoint_state
	if result.won and not external and not data.tutorial:
		save_error = progress.record(result)
	finished.emit(result)


func request_exit() -> void:
	if not _exited:
		_exited = true
		exit_requested.emit()


func next_level() -> SideLevelData:
	var index: int = LEVELS.find(data) + 1
	return LEVELS[index] if index < LEVELS.size() else null
