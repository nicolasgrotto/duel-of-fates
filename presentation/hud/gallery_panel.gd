class_name GalleryPanel
extends CanvasLayer

signal caster_changed(index: int)
signal entry_staged(index: int)
signal caster_required(character_id: StringName, entry_index: int)

enum Section { POWERS, FINISHERS }

const FINISHER_WIELDER: StringName = &"finisher_wielder"
const FINISHER_SIGNATURE: StringName = &"finisher_signature"
const SIGNATURE_WIELDERS: Array[StringName] = [&"guardian", &"wasp", &"mirror", &"bastion", &"reaper", &"heron", &"corsair", &"lynx"]
const FINISHER_WIELDERS: Array[StringName] = [&"guardian", &"shadow", &"bastion", &"wasp", &"mirror", &"ember", &"heron", &"reaper", &"corsair"]
const PALETTE: UiPalette = preload("res://ui/palette.tres")
const CATALOG: PowerCatalog = preload("res://data/powers/catalog.tres")
const TOP_MARGIN: float = 120.0
const BOTTOM_MARGIN: float = 36.0
const TOUCH_BAR_DISTANCE: float = 86.0
const CHIP_GAP: int = 18
const CHIP_LINE: float = 2.0
const TARGET_POWERS: Dictionary = {
	GalleryTarget.Behavior.BARRIER: &"barrier",
	GalleryTarget.Behavior.ABSORPTION: &"absorption",
	GalleryTarget.Behavior.LIGHTNING: &"lightning",
}
const TARGET_KEYS: Dictionary = {
	GalleryTarget.Behavior.STAND: "GALLERY_TARGET_STAND",
	GalleryTarget.Behavior.GUARD: "GALLERY_TARGET_GUARD",
	GalleryTarget.Behavior.BARRIER: "GALLERY_TARGET_BARRIER",
	GalleryTarget.Behavior.ABSORPTION: "GALLERY_TARGET_ABSORPTION",
	GalleryTarget.Behavior.AIR: "GALLERY_TARGET_AIR",
	GalleryTarget.Behavior.LIGHTNING: "GALLERY_TARGET_LIGHTNING",
}
const SIDE_KEYS: Dictionary = {
	PowerData.Path.COMMON: "GALLERY_SIDE_COMMON",
	PowerData.Path.AURORA: "GALLERY_SIDE_AURORA",
	PowerData.Path.ECLIPSE: "GALLERY_SIDE_ECLIPSE",
}
const LOCKED_ALPHA: float = 0.35

var section: Section = Section.POWERS
var runner: TickRunner
var config: TrainingConfig
var caster: GalleryCaster = GalleryCaster.new()
var target: GalleryTarget = GalleryTarget.new()
var caster_index: int = 0

var _entries: Array[Resource] = []
var _entry_index: int = 0
var _tier: int = 2
var _repeat: bool = true
var _finishers: bool = false
var _round: int = 0
var _wait: int = 0
var _pause: int = 0
var _cast_requested: bool = true
var _name: Label
var _description: Label
var _side: Label
var _details: Label
var _chips: Array[Label] = []
var _underlines: Array[ColorRect] = []
var _footer: Label


func setup(tick_runner: TickRunner, training_config: TrainingConfig) -> void:
	layer = 11
	runner = tick_runner
	config = training_config
	collect_entries()
	_build()


func collect_entries() -> void:
	if section == Section.FINISHERS:
		_entries.assign(signature_finisher_entries())
		_entries.append_array(family_finisher_entries())
	else:
		_entries.assign(CATALOG.powers)
		_entries.append_array(CATALOG.techniques)


static func family_finisher_entries() -> Array[MoveData]:
	var entries: Array[MoveData] = []
	for id in FINISHER_WIELDERS:
		var character: CharacterData = DuelMode.character(id)
		for finisher in character.finisher_pool.finishers:
			var wielder: StringName = _pool_wielder(id, finisher)
			entries.append(_finisher_entry(DuelMode.character(wielder).heavy, Finisher.catalog().find(finisher).kind(), wielder))
	return entries


static func _pool_wielder(id: StringName, finisher: StringName) -> StringName:
	var weapons: Array[WeaponData.Kind] = Finisher.catalog().find(finisher).requirements.killer_weapons
	var character: CharacterData = DuelMode.character(id)
	if weapons.is_empty() or weapons.has(character.weapon.kind):
		return id
	for other in CharacterRoster.IDS:
		var candidate: CharacterData = DuelMode.character(other)
		if candidate.finisher_pool == character.finisher_pool and weapons.has(candidate.weapon.kind):
			return other
	return id


static func signature_finisher_entries() -> Array[MoveData]:
	var entries: Array[MoveData] = []
	var seen: Array[int] = []
	for id in SIGNATURE_WIELDERS:
		var character: CharacterData = DuelMode.character(id)
		for move in [character.heavy, character.forward_heavy]:
			if move.cinematic_finisher != Finisher.Kind.NONE and not seen.has(move.cinematic_finisher):
				seen.append(move.cinematic_finisher)
				var entry: MoveData = _finisher_entry(move, move.cinematic_finisher, id)
				entry.set_meta(FINISHER_SIGNATURE, true)
				entries.append(entry)
	return entries


static func _finisher_entry(source: MoveData, kind: Finisher.Kind, wielder: StringName) -> MoveData:
	var move: MoveData = source.duplicate() as MoveData
	move.kind = MoveData.Kind.TECHNIQUE
	move.cinematic_finisher = kind
	move.set_meta(FINISHER_WIELDER, wielder)
	return move


static func is_finisher_entry(entry: Resource) -> bool:
	return entry != null and entry.has_meta(FINISHER_WIELDER)


func controllers() -> Array[FighterController]:
	var list: Array[FighterController] = [caster, target]
	if caster_index == 1:
		list.reverse()
	return list


func _build() -> void:
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	column.grow_horizontal = Control.GROW_DIRECTION_BOTH
	column.offset_top = TOP_MARGIN
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(column)
	_name = _centered(column, &"FighterNameLabel")
	_description = _centered(column, &"InfoLabel")
	_side = _centered(column, &"CaptionLabel")
	var chips: HBoxContainer = HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override(&"separation", CHIP_GAP)
	chips.visible = section == Section.POWERS
	column.add_child(chips)
	for tier in PALETTE.flow_tiers.size():
		var chip: VBoxContainer = VBoxContainer.new()
		var label: Label = Label.new()
		label.theme_type_variation = &"InfoLabel"
		label.text = tr("GALLERY_TIER").format({"tier": tier + 1})
		chip.add_child(label)
		var underline: ColorRect = ColorRect.new()
		underline.color = PALETTE.flow_tiers[tier]
		underline.custom_minimum_size = Vector2(0.0, CHIP_LINE)
		chip.add_child(underline)
		chips.add_child(chip)
		_chips.append(label)
		_underlines.append(underline)
	_details = _centered(column, &"CaptionLabel")
	_footer = Label.new()
	_footer.theme_type_variation = &"HintLabel"
	_footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_footer.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_footer.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_footer.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_footer.offset_bottom = -BOTTOM_MARGIN
	add_child(_footer)
	_footer.text = ControlHints.line(_footer_hints())
	var touch_bar: TouchActionBar = TouchActionBar.new()
	add_child(touch_bar)
	touch_bar.dock_bottom(TOUCH_BAR_DISTANCE)
	touch_bar.set_actions(_touch_entries())


func _touch_entries() -> Array[Dictionary]:
	var entries: Array[Dictionary] = [
		TouchActionBar.entry(&"ui_left", "‹  " + tr("HINT_GALLERY_FINISHER_ENTRY" if section == Section.FINISHERS else "HINT_GALLERY_ENTRY")),
		TouchActionBar.entry(&"ui_right", tr("HINT_GALLERY_FINISHER_ENTRY" if section == Section.FINISHERS else "HINT_GALLERY_ENTRY") + "  ›"),
	]
	if section == Section.POWERS:
		entries.append_array([
			TouchActionBar.entry(&"ui_up", tr("HINT_GALLERY_TIER") + " +"), TouchActionBar.entry(&"gallery_target", tr("HINT_GALLERY_TARGET")),
			TouchActionBar.entry(&"gallery_swap", tr("HINT_GALLERY_SWAP")), TouchActionBar.entry(&"gallery_finisher", tr("HINT_GALLERY_FINISHER")),
		])
	entries.append_array([
		TouchActionBar.entry(&"gallery_repeat", tr("HINT_GALLERY_REPEAT")),
		TouchActionBar.entry(&"ui_accept", tr("HINT_GALLERY_REPLAY" if section == Section.FINISHERS else "HINT_GALLERY_CAST")),
		TouchActionBar.entry(&"p1_pause", tr("HINT_PAUSE")),
	])
	return entries


func _footer_hints() -> PackedStringArray:
	if section == Section.FINISHERS:
		return PackedStringArray([
			"← →  " + tr("HINT_GALLERY_FINISHER_ENTRY"),
			ControlHints.hint(&"gallery_repeat", "HINT_GALLERY_REPEAT"),
			ControlHints.hint(&"ui_accept", "HINT_GALLERY_REPLAY"),
			ControlHints.hint(&"p1_pause", "HINT_PAUSE"),
		])
	return PackedStringArray([
		"← →  " + tr("HINT_GALLERY_ENTRY"), "↑ ↓  " + tr("HINT_GALLERY_TIER"),
		ControlHints.hint(&"gallery_target", "HINT_GALLERY_TARGET"), ControlHints.hint(&"gallery_repeat", "HINT_GALLERY_REPEAT"),
		ControlHints.hint(&"gallery_swap", "HINT_GALLERY_SWAP"), ControlHints.hint(&"gallery_finisher", "HINT_GALLERY_FINISHER"),
		ControlHints.hint(&"ui_accept", "HINT_GALLERY_CAST"),
		ControlHints.hint(&"p1_pause", "HINT_PAUSE"),
	])


func _centered(parent: Control, variation: StringName) -> Label:
	var label: Label = Label.new()
	label.theme_type_variation = variation
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)
	return label


func _powers_only(event: InputEvent) -> bool:
	for action in [&"ui_up", &"ui_down", &"gallery_target", &"gallery_finisher", &"gallery_swap"]:
		if event.is_action_pressed(action):
			return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if section == Section.FINISHERS and _powers_only(event):
		return
	if event.is_action_pressed(&"ui_right"):
		_select(_entry_index + 1)
	elif event.is_action_pressed(&"ui_left"):
		_select(_entry_index - 1)
	elif event.is_action_pressed(&"ui_up"):
		_tier = mini(_tier + 1, PALETTE.flow_tiers.size() - 1)
		_restart()
	elif event.is_action_pressed(&"ui_down"):
		_tier = maxi(_tier - 1, 0)
		_restart()
	elif event.is_action_pressed(&"gallery_target"):
		target.behavior = ((target.behavior + 1) % GalleryTarget.Behavior.size()) as GalleryTarget.Behavior
		_restart()
	elif event.is_action_pressed(&"gallery_repeat"):
		_repeat = not _repeat
	elif event.is_action_pressed(&"gallery_finisher"):
		_finishers = not _finishers
		_restart()
	elif event.is_action_pressed(&"gallery_swap"):
		caster_index = 1 - caster_index
		runner.controllers = controllers()
		caster_changed.emit(caster_index)
		_restart()
	elif event.is_action_pressed(&"ui_accept"):
		_restart()
	else:
		return
	AudioDirector.play_ui(&"ui_move")
	get_viewport().set_input_as_handled()


func _select(index: int) -> void:
	_entry_index = posmod(index, _entries.size())
	var wielder: StringName = wielder_for(_entries[_entry_index] as MoveData, runner.sim.fighters[caster_index].character)
	if wielder != &"":
		caster_required.emit(wielder, _entry_index)
		return
	_restart()


func start_at(index: int) -> void:
	_entry_index = posmod(index, _entries.size())
	_restart()


static func wielder_for(technique: MoveData, current: CharacterData) -> StringName:
	if is_finisher_entry(technique):
		var wielder: StringName = technique.get_meta(FINISHER_WIELDER)
		return &"" if current.id == wielder else wielder
	if technique == null or technique.usable_by(current):
		return &""
	for id in DuelMode.CAST:
		var data: CharacterData = DuelMode.character(id)
		if technique.usable_by(data):
			return id
	return &""


func _restart() -> void:
	_cast_requested = true
	_wait = 0
	_pause = 0


func on_ticked() -> void:
	var sim: MatchSimulation = runner.sim
	if sim.phase != MatchSimulation.Phase.FIGHT:
		_refresh(sim)
		return
	if sim.round_number != _round:
		_round = sim.round_number
		_cast_requested = _cast_requested or _repeat
	_wait -= 1
	if _wait > 0 and demonstrating(sim):
		_pause = Ticks.from_seconds(config.gallery_pause)
	else:
		_pause -= 1
	if (_cast_requested or _pause <= 0) and (_repeat or _cast_requested):
		_stage(sim)
	_refresh(sim)


func demonstrating(sim: MatchSimulation) -> bool:
	if sim.cinematic_ticks > 0:
		return true
	var fighter: FighterState = sim.fighters[caster_index]
	if fighter.is_casting() or fighter.is_attacking() or fighter.blade_out or fighter.rain_ticks > 0 or fighter.singularity_ticks > 0 or fighter.instinct_ticks > 0:
		return true
	if sim.fighters[1 - caster_index].state == FighterState.State.HELD:
		return true
	for hazard in sim.hazards:
		if hazard.active:
			return true
	for projectile in sim.projectiles:
		if projectile.active and projectile.kind != Projectile.Kind.ARSENAL:
			return true
	return false


func _stage(sim: MatchSimulation) -> void:
	_cast_requested = false
	sim.restage()
	var entry: Resource = _entries[_entry_index]
	var power: PowerData = entry as PowerData
	var technique: MoveData = entry as MoveData
	var fighter: FighterState = sim.fighters[caster_index]
	var other: FighterState = sim.fighters[1 - caster_index]
	fighter.set_flow_level(sim.config.flow.tier_floors[_tier], sim.config)
	other.set_flow_level(config.gallery_target_level, sim.config)
	var caster_powers: Array[PowerData] = [power, null, null]
	fighter.equip_powers(caster_powers)
	if technique != null:
		fighter.character.technique_forward = technique
		fighter.character.technique_air = technique
	if power != null:
		_close_in(sim, power.targeted_reach(fighter.flow_tier))
	elif not technique.throws_blade and technique.projectile_range <= 0.0:
		_close_in(sim, technique.reach + technique.lunge)
	var finishing: bool = (_finishers or is_finisher_entry(entry)) and has_finisher(entry)
	sim.rules.endless_finishers = finishing
	target.finishing = finishing
	if finishing:
		var health: float = config.gallery_finisher_health
		if power != null and power.kind == PowerData.Kind.SINGULARITY:
			var waves: float = ceilf((power.duration - power.formation - power.suspension) / power.pulse_interval)
			var table: InteractionTable = power.interaction if power.interaction != null else sim.basic_table
			health += waves * power.extraction_damage * fighter.flow_potency * table.band_for(fighter.flow_level - other.flow_level).scale
		other.health = minf(health, other.max_health)
	var target_powers: Array[PowerData] = [null if finishing else CATALOG.find(TARGET_POWERS.get(target.behavior, &"")), null, null]
	other.equip_powers(target_powers)
	entry_staged.emit(caster_index)
	if power != null and _tier < power.min_tier(sim.config.flow):
		return
	caster.perform(power, technique)
	_wait = Ticks.from_seconds(config.gallery_max_time)
	_pause = Ticks.from_seconds(config.gallery_pause)


static func category_color(entry: Resource) -> Color:
	var power: PowerData = entry as PowerData
	if power == null:
		return PALETTE.secondary
	match power.path:
		PowerData.Path.AURORA:
			return PALETTE.aurora
		PowerData.Path.ECLIPSE:
			return PALETTE.eclipse
	return PALETTE.text


static func has_finisher(entry: Resource) -> bool:
	var power: PowerData = entry as PowerData
	if power != null:
		return power.finisher != Finisher.Kind.NONE
	return (entry as MoveData).cinematic_finisher != Finisher.Kind.NONE


func _close_in(sim: MatchSimulation, reach: float) -> void:
	if reach <= 0.0:
		return
	var gap: float = minf(sim.config.round_start_distance - sim.config.body_width, reach * config.gallery_reach_ratio)
	var half: float = (gap + sim.config.body_width) * 0.5
	var first: FighterState = sim.fighters[0]
	var second: FighterState = sim.fighters[1]
	first.x = -half
	second.x = half


func _entry_name(entry: Resource, power: PowerData) -> String:
	if power != null:
		return power.name_key
	if is_finisher_entry(entry):
		return Finisher.catalog().entry((entry as MoveData).cinematic_finisher).name_key()
	return PowerCatalog.technique_key(entry as MoveData)


func _refresh(sim: MatchSimulation) -> void:
	var entry: Resource = _entries[_entry_index]
	var power: PowerData = entry as PowerData
	_name.text = "‹ %s ›" % tr(_entry_name(entry, power))
	_name.add_theme_color_override(&"font_color", category_color(entry))
	_description.text = tr(power.description_key) if power != null else ""
	_side.text = tr(_side_key(entry, power))
	var lowest: int = power.min_tier(sim.config.flow) if power != null else 0
	for tier in _chips.size():
		var active: bool = tier == _tier
		var locked: bool = tier < lowest
		_chips[tier].modulate.a = (1.0 if active else 0.4) * (LOCKED_ALPHA if locked else 1.0)
		_underlines[tier].modulate.a = (1.0 if active else 0.25) * (LOCKED_ALPHA if locked else 1.0)
	var details: PackedStringArray = PackedStringArray([
		tr("GALLERY_TARGET").format({"target": tr(TARGET_KEYS[target.behavior])}),
		tr("GALLERY_REPEAT_ON" if _repeat else "GALLERY_REPEAT_OFF"),
	])
	if lowest > 0:
		details.insert(0, tr("POWER_TIER_REQUIRED").format({"tier": lowest + 1, "level": power.min_level}))
	if section == Section.FINISHERS:
		details = PackedStringArray([tr("GALLERY_REPEAT_ON" if _repeat else "GALLERY_REPEAT_OFF")])
	elif has_finisher(entry):
		details.append(tr("GALLERY_FINISHER_ON" if _finishers else "GALLERY_FINISHER_OFF"))
	_details.text = ControlHints.line(details)


func _side_key(entry: Resource, power: PowerData) -> String:
	if power != null:
		return SIDE_KEYS[power.path]
	if entry.has_meta(FINISHER_SIGNATURE):
		return "GALLERY_SIDE_SIGNATURE"
	return "GALLERY_SIDE_FINISHER" if is_finisher_entry(entry) else "GALLERY_SIDE_TECHNIQUE"
