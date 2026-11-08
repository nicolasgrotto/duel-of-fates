class_name TouchActionSink
extends RefCounted

var emitter: Callable = Input.parse_input_event
var _sources: Dictionary = {}
var _emitted: Dictionary = {}
var _analog: Dictionary = {}


func set_strength(source: StringName, action: StringName, strength: float, analog: bool = false) -> void:
	if action == &"":
		return
	var by_source: Dictionary = _sources.get_or_add(action, {})
	if strength > 0.0:
		by_source[source] = strength
	else:
		by_source.erase(source)
	_analog[action] = analog
	_sync(action)


func release_source(source: StringName) -> void:
	for action in _sources.keys():
		if _sources[action].has(source):
			_sources[action].erase(source)
			_sync(action)


func release_all() -> void:
	for action in _sources.keys():
		_sources[action].clear()
		_sync(action)


func tap(action: StringName) -> void:
	if action == &"":
		return
	_emit(action, true, 1.0)
	_emit(action, false, 0.0)


func strength(action: StringName) -> float:
	return _emitted.get(action, 0.0)


func is_pressed(action: StringName) -> bool:
	return strength(action) > 0.0


func held_actions() -> Array[StringName]:
	var held: Array[StringName] = []
	for action in _emitted:
		if _emitted[action] > 0.0:
			held.append(action)
	return held


func _sync(action: StringName) -> void:
	var target: float = 0.0
	for value in _sources[action].values():
		target = maxf(target, value)
	var previous: float = _emitted.get(action, 0.0)
	if target > 0.0 and previous <= 0.0:
		_emit(action, true, target)
	elif target <= 0.0 and previous > 0.0:
		_emit(action, false, 0.0)
	elif target > 0.0 and _analog.get(action, false) and not is_equal_approx(target, previous):
		_emit(action, true, target)


func _emit(action: StringName, pressed: bool, value: float) -> void:
	_emitted[action] = value
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = pressed
	event.strength = value
	emitter.call(event)
