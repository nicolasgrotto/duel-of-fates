class_name FogBand
extends Node2D

@export var color: Color = Color(0.45, 0.55, 0.7, 1.0)
@export var top: float = -300.0
@export var bottom: float = 0.0
@export var span: float = 3600.0
@export var steps: int = 4
@export var peak_alpha: float = 0.12
@export var wave: float = 18.0
@export var wave_length: float = 420.0
@export var drift: float = 6.0
@export var column: float = 36.0

var _time: float = 0.0
var _reduced: bool = false


func _ready() -> void:
	_reduced = Settings.reduced_effects
	light_mask = 0


func _process(delta: float) -> void:
	if _reduced:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	var grid: float = PixelGrid.units
	var band: float = (bottom - top) / maxf(steps, 1)
	var x: float = -span * 0.5
	while x < span * 0.5:
		var lift: float = snappedf(sin((x + _time * drift) / wave_length * TAU) * wave, grid)
		for step in steps:
			var y: float = snappedf(top + step * band + lift * (1.0 - float(step) / steps), grid)
			var alpha: float = peak_alpha * float(step + 1) / steps
			draw_rect(Rect2(x, y, column, snappedf(band, grid) + grid), Color(color, alpha))
		x += column
