class_name PixelGrid
extends RefCounted

static var units: float = (load("res://data/balance/effects_config.tres") as EffectsConfig).units_per_pixel


static func cell() -> Vector2:
	return Vector2(units, units)
