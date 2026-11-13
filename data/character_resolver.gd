class_name CharacterResolver
extends RefCounted


static func resolve(data: CharacterData) -> CharacterData:
	if data == null or data.combat_style == null:
		return data
	var layers: Array[StyleMoves] = _layers(data)
	if not layers.any(func(layer: StyleMoves) -> bool: return layer.fills(data)):
		return data
	var resolved: CharacterData = data.duplicate() as CharacterData
	for layer in layers:
		layer.fill(resolved)
	return resolved


static func _layers(data: CharacterData) -> Array[StyleMoves]:
	var layers: Array[StyleMoves] = []
	var variant: StyleVariant = data.combat_style.variant_for(data.weapon) if data.weapon != null else null
	if variant != null:
		layers.append(variant)
	layers.append(data.combat_style)
	return layers
