extends RefCounted

var rects: Array[Rect2] = []
var hits: PackedInt32Array = []
var count: int = 0
var _origin: float = 0.0
var _cell: float = 256.0
var _buckets: Array[PackedInt32Array] = []
var _stamps: PackedInt32Array = []
var _stamp: int = 0


func build(source: Array[Rect2], bounds: Rect2, cell_width: float) -> void:
	rects = source
	_origin = bounds.position.x
	_cell = maxf(cell_width, 1.0)
	var cells: int = maxi(1, ceili(bounds.size.x / _cell) + 1)
	_buckets.resize(cells)
	for index in cells:
		_buckets[index] = PackedInt32Array()
	for index in rects.size():
		for cell in range(_cell_of(rects[index].position.x), _cell_of(rects[index].end.x) + 1):
			_buckets[cell].append(index)
	_stamps.resize(rects.size())
	_stamps.fill(0)
	hits.resize(rects.size())
	_stamp = 0


func query(from_x: float, to_x: float) -> void:
	_stamp += 1
	count = 0
	for cell in range(_cell_of(minf(from_x, to_x)), _cell_of(maxf(from_x, to_x)) + 1):
		for index in _buckets[cell]:
			if _stamps[index] != _stamp:
				_stamps[index] = _stamp
				_insert(index)


func _insert(index: int) -> void:
	var at: int = count
	while at > 0 and hits[at - 1] > index:
		hits[at] = hits[at - 1]
		at -= 1
	hits[at] = index
	count += 1


func _cell_of(x: float) -> int:
	return clampi(int(floorf((x - _origin) / _cell)), 0, _buckets.size() - 1)
