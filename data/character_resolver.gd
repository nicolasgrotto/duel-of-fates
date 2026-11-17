class_name CharacterResolver
extends RefCounted

const PACED_META: StringName = &"style_cadence_applied"


static func resolve(data: CharacterData) -> CharacterData:
	if data == null or data.combat_style == null:
		return data
	var layers: Array[StyleMoves] = _layers(data)
	var cadence: StyleCadence = data.combat_style.cadence
	var paced: bool = cadence != null and not cadence.is_neutral() and not data.has_meta(PACED_META)
	if not paced and not layers.any(func(layer: StyleMoves) -> bool: return layer.fills(data)):
		return data
	var resolved: CharacterData = data.duplicate() as CharacterData
	for layer in layers:
		layer.fill(resolved)
	if paced:
		_pace(resolved, cadence)
	return resolved


static func _pace(data: CharacterData, cadence: StyleCadence) -> void:
	var chain: Array[MoveData] = []
	for move in data.light_chain:
		chain.append(cadence.scaled(move, false))
	data.light_chain = chain
	data.heavy = _paced_heavy(data.heavy, cadence)
	data.forward_heavy = _paced_heavy(data.forward_heavy, cadence)
	data.set_meta(PACED_META, true)


static func _paced_heavy(move: MoveData, cadence: StyleCadence) -> MoveData:
	var paced: MoveData = cadence.scaled(move, true)
	if paced == null or paced.routes.is_empty():
		return paced
	if paced == move:
		paced = move.duplicate() as MoveData
	var routes: Array[ChainRoute] = []
	for route in paced.routes:
		var copy: ChainRoute = route.duplicate() as ChainRoute
		copy.move = cadence.scaled(route.move, true)
		routes.append(copy)
	paced.routes = routes
	return paced


static func _layers(data: CharacterData) -> Array[StyleMoves]:
	var layers: Array[StyleMoves] = []
	var variant: StyleVariant = data.combat_style.variant_for(data.weapon) if data.weapon != null else null
	if variant != null:
		layers.append(variant)
	layers.append(data.combat_style)
	return layers
