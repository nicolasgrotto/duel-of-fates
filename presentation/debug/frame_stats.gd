class_name FrameStats
extends RefCounted

const CAPACITY: int = 14400
const SPIKE_MS: float = 25.0
const MICROSECONDS: float = 1000.0

var seconds: float = 0.0
var frames: int = 0
var spikes: int = 0
var typical_ms: float = 0.0
var worst_ms: float = 0.0
var low_ms: float = 0.0

var _samples: PackedFloat32Array = []
var _last_usec: int = 0


func _init() -> void:
	_samples.resize(CAPACITY)


func reset() -> void:
	seconds = 0.0
	frames = 0
	spikes = 0
	typical_ms = 0.0
	worst_ms = 0.0
	low_ms = 0.0
	_last_usec = 0


func tick() -> void:
	var now: int = Time.get_ticks_usec()
	if _last_usec != 0:
		add((now - _last_usec) / MICROSECONDS)
	_last_usec = now


func add(frame_ms: float) -> void:
	_samples[frames % CAPACITY] = frame_ms
	frames += 1
	seconds += frame_ms / MICROSECONDS
	worst_ms = maxf(worst_ms, frame_ms)
	if frame_ms > SPIKE_MS:
		spikes += 1


func refresh() -> void:
	var count: int = mini(frames, CAPACITY)
	if count == 0:
		return
	var sorted: PackedFloat32Array = _samples.slice(0, count)
	sorted.sort()
	typical_ms = sorted[count / 2]
	low_ms = sorted[mini(int(count * 0.99), count - 1)]


static func fps(frame_ms: float) -> float:
	return MICROSECONDS / frame_ms if frame_ms > 0.0 else 0.0
