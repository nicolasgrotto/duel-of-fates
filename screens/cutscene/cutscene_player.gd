class_name CutscenePlayer
extends RefCounted

var data: CutsceneData
var index: int = 0
var time: float = 0.0
var elapsed: float = 0.0
var reduced: bool = false
var finished: bool = false
var skip_hold: float = 0.0
var _completed: Callable


func start(scene: CutsceneData, completed: Callable, reduced_effects: bool) -> void:
	data = scene
	_completed = completed
	reduced = reduced_effects
	index = 0
	time = 0.0
	elapsed = 0.0
	skip_hold = 0.0
	finished = data.panels.is_empty()
	if finished and _completed.is_valid():
		_completed.call()


func panel() -> CutscenePanel:
	return data.panels[mini(index, data.panels.size() - 1)]


func tick(delta: float, skip_held: bool) -> void:
	if finished:
		return
	elapsed += delta
	skip_hold = skip_hold + delta if skip_held else 0.0
	if skip_hold >= data.skip_hold_seconds:
		skip()
		return
	time += delta
	if time >= panel().seconds:
		advance()


func advance() -> void:
	if finished:
		return
	index += 1
	time = 0.0
	if index >= data.panels.size():
		_finish()


func skip() -> void:
	_finish()


func progress() -> float:
	return clampf(time / maxf(panel().seconds, 0.001), 0.0, 1.0)


func camera() -> Vector2:
	var current: CutscenePanel = panel()
	if reduced:
		return current.camera_from
	return current.camera_from.lerp(current.camera_to, smoothstep(0.0, 1.0, progress()))


func layer_offset(layer: int) -> Vector2:
	if reduced:
		return Vector2.ZERO
	return (camera() - panel().camera_from) * (1.0 - panel().depth(layer))


func opacity() -> float:
	var fade: float = maxf(data.fade_seconds, 0.001)
	var into: float = clampf(time / fade, 0.0, 1.0)
	var out: float = clampf((panel().seconds - time) / fade, 0.0, 1.0)
	return minf(into, out)


func letterbox() -> float:
	return clampf(elapsed / maxf(data.letterbox_seconds, 0.001), 0.0, 1.0)


func _finish() -> void:
	if finished:
		return
	finished = true
	if _completed.is_valid():
		_completed.call()
