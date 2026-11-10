extends RefCounted

const NEUTRAL: String = "neutral"
const REFINERY: String = "refinery"
const CITADEL: String = "citadel"
const NAMES: PackedStringArray = [NEUTRAL, REFINERY, CITADEL]
const REFINERY_ARENA: ArenaData = preload("res://data/arenas/refinery_platform.tres")
const CITADEL_ARENA: ArenaData = preload("res://data/arenas/eclipse_citadel.tres")


static func arena(light: String) -> ArenaData:
	return CITADEL_ARENA if light == CITADEL else REFINERY_ARENA


static func apply(screen: Node, light: String) -> void:
	if light != NEUTRAL:
		return
	var powers: PowerView = screen._powers
	powers.base_ambient = Color.WHITE
	powers.ambient.color = Color.WHITE
	screen._set_screen_glow(false)
	for view: FighterView in screen._views:
		view._light.enabled = false
		if view._second_light != null:
			view._second_light.enabled = false
