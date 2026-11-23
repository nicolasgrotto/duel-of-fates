class_name DummyController
extends FighterController

enum Behavior { STAND, GUARD, ATTACK, PLAYBACK, HEAVY, MIRROR, SHOOT }

var behavior: Behavior = Behavior.STAND
var keeps_room: bool = false
var playback: IntentRecording = IntentRecording.new(1)
var _config: TrainingConfig
var _ticks: int = 0
var _attacks: int = 0
var _cursor: int = 0
var _next_heavy: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _making_room: bool = false


func _init(config: TrainingConfig, dummy_seed: int = 0) -> void:
	_config = config
	_rng.seed = dummy_seed


func set_behavior(new_behavior: Behavior) -> void:
	behavior = new_behavior
	_ticks = 0
	_cursor = 0


func produce(sim: MatchSimulation, fighter_index: int, intent: Intent) -> void:
	intent.clear()
	_ticks += 1
	if keeps_room and _walks_out_of_the_corner(sim, fighter_index, intent):
		return
	match behavior:
		Behavior.GUARD:
			intent.hold(Intent.Command.BLOCK)
		Behavior.ATTACK:
			if _ticks % Ticks.from_seconds(_config.dummy_attack_interval) == 0:
				_attacks += 1
				var heavy: bool = _config.dummy_heavy_every > 0 and _attacks % _config.dummy_heavy_every == 0
				intent.press(Intent.Command.HEAVY if heavy else Intent.Command.LIGHT)
		Behavior.PLAYBACK:
			_play(sim.fighters[fighter_index].facing, intent)
		Behavior.HEAVY:
			if _ticks >= _next_heavy:
				intent.press(Intent.Command.HEAVY)
				_next_heavy = _ticks + Ticks.from_seconds(_rng.randf_range(_config.heavy_interval_min, _config.heavy_interval_max))
		Behavior.MIRROR:
			_mirror(sim, fighter_index, intent)
		Behavior.SHOOT:
			if _ticks % Ticks.from_seconds(_config.dummy_shot_interval) == 0:
				intent.move_x = sim.fighters[fighter_index].facing
				intent.press(Intent.Command.SPECIAL)


func _walks_out_of_the_corner(sim: MatchSimulation, fighter_index: int, intent: Intent) -> bool:
	var me: FighterState = sim.fighters[fighter_index]
	var other: FighterState = sim.opponent_of(me)
	var config: CombatConfig = sim.config
	var wall_behind: bool = signf(me.x) != signf(other.x - me.x)
	var room: float = config.half_width() - config.body_width * 0.5 - absf(me.x)
	var needed: float = config.spacing() + config.spin_dodge_clearance
	if not wall_behind or not me.is_free():
		_making_room = false
		return false
	if room < needed:
		_making_room = true
	elif room >= needed + _config.dummy_room_margin:
		_making_room = false
	if _making_room:
		intent.move_x = -int(signf(me.x))
		if CombatGeometry.gap(config, me, other) <= config.spin_dodge_range:
			intent.press(Intent.Command.DODGE)
	return _making_room


func _mirror(sim: MatchSimulation, fighter_index: int, intent: Intent) -> void:
	var me: FighterState = sim.fighters[fighter_index]
	var other: FighterState = sim.opponent_of(me)
	if me.is_attacking() or not other.is_attacking() or other.move == null or other.move_phase != FighterState.Phase.STARTUP:
		return
	intent.press(Intent.Command.HEAVY if other.move.is_heavy() else Intent.Command.LIGHT)


func _play(facing: int, intent: Intent) -> void:
	if playback.length() == 0:
		return
	intent.unpack_relative(playback.packed_at(_cursor), facing)
	_cursor = (_cursor + 1) % playback.length()


func debug_lines() -> PackedStringArray:
	return PackedStringArray(["dummy %s" % Behavior.keys()[behavior].to_lower()])
