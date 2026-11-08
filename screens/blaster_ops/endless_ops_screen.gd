extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const MARGIN: float = 44.0
const GAP: int = 20
const SIDE_WIDTH: float = 530.0
const LINE_GAP: int = 12
const SECTION_GAP: float = 6.0

var run: EndlessOpsRun
var checkpoint_path: String = EndlessOpsCheckpoint.PATH
var _body: HBoxContainer
var _heading: Label
var _instruction: Label
var _seed: SpinBox
var _footer: KeyFooter
var _status: Label
var _menu: TacticalList


func _ready() -> void:
	InfiltrationBindings.install(Settings.blaster_ops_keys, Settings.blaster_ops_buttons)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var ground: ColorRect = ColorRect.new()
	ground.color = PALETTE.tactical_ground
	ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(ground)
	var root: VBoxContainer = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = MARGIN
	root.offset_right = -MARGIN
	root.offset_top = MARGIN
	root.offset_bottom = -MARGIN
	root.add_theme_constant_override(&"separation", GAP)
	add_child(root)
	_heading = _label(tr("ENDLESS_TITLE"), &"TacticalNameLabel")
	root.add_child(_heading)
	_instruction = _label("", &"TacticalBodyLabel")
	root.add_child(_instruction)
	_body = HBoxContainer.new()
	_body.add_theme_constant_override(&"separation", GAP)
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_body)
	_status = _label("", &"TacticalNoteLabel")
	root.add_child(_status)
	_footer = KeyFooter.new()
	root.add_child(_footer)
	_footer.set_hints([{"keys": PackedStringArray([ControlHints.key_label(&"ui_accept")]), "text": tr("HINT_CONFIRM")}, {"keys": PackedStringArray([ControlHints.key_label(&"ui_cancel")]), "text": tr("HINT_BACK")}])


func open(params: Dictionary) -> void:
	checkpoint_path = params.get("checkpoint_path", EndlessOpsCheckpoint.PATH)
	run = params.get("run")
	_refresh()


func _label(text: String, variation: StringName) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label


func _panel(width: float = 0.0) -> VBoxContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = &"TacticalDetailPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL if width == 0.0 else Control.SIZE_FILL
	panel.custom_minimum_size.x = width
	_body.add_child(panel)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override(&"separation", GAP)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(column)
	return column


func _list(column: VBoxContainer) -> TacticalList:
	var list: TacticalList = TacticalList.new()
	list.row_height = 64.0
	list.chosen.connect(_choose)
	column.add_child(list)
	return list


func _refresh() -> void:
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	_menu = null
	_status.text = ""
	if run == null:
		_home()
		return
	_heading.text = tr("ENDLESS_TUTORIAL" if run.tutorial else "ENDLESS_TITLE")
	_instruction.text = tr("ENDLESS_CHOOSE_UPGRADE" if run.phase == EndlessOpsRun.Phase.UPGRADE else "ENDLESS_CHOOSE_EVENT" if run.phase == EndlessOpsRun.Phase.EVENT else "ENDLESS_CHOOSE_ROUTE")
	if run.phase == EndlessOpsRun.Phase.ROUTE:
		var route: EndlessOpsRoute = EndlessOpsRoute.new()
		route.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_body.add_child(route)
		route.room_chosen.connect(_enter)
		route.room_highlighted.connect(_highlight_room)
		route.show_run(run)
	elif run.phase == EndlessOpsRun.Phase.UPGRADE:
		_upgrades(_panel())
	elif run.phase == EndlessOpsRun.Phase.EVENT:
		_events(_panel())
	else:
		_result(_panel())
	_details(_panel(SIDE_WIDTH))


func _home() -> void:
	_instruction.text = tr("ENDLESS_INTRO")
	var column: VBoxContainer = _panel()
	_menu = _list(column)
	_menu.add_item(&"tutorial", tr("ENDLESS_TUTORIAL"))
	_menu.add_item(&"new", tr("ENDLESS_NEW"))
	if EndlessOpsCheckpoint.load_run(checkpoint_path) != null:
		_menu.add_item(&"resume", tr("ENDLESS_RESUME"))
	_menu.add_item(&"back", tr("MENU_BACK"))
	var side: VBoxContainer = _panel(SIDE_WIDTH)
	side.add_child(_label(tr("ENDLESS_SEED"), &"TacticalBodyLabel"))
	_seed = SpinBox.new()
	_seed.min_value = 0
	_seed.max_value = EndlessOpsRun.CATALOG.seed_limit
	_seed.step = 1
	_seed.value = int(Time.get_unix_time_from_system()) % EndlessOpsRun.CATALOG.seed_limit
	_seed.allow_greater = false
	side.add_child(_seed)
	side.add_child(_label(tr("INF_CHARACTER").format({"name": tr(InfiltrationMode.look_character().name_key)}) + "\n" + tr("OPS_WEAPON_ROW").format({"name": tr(BlasterOpsTraining.weapon_name_key(InfiltrationMode.look_character(), InfiltrationMode.look_weapon()))}), &"TacticalNoteLabel"))
	side.add_child(_label(tr("ENDLESS_SAVE_RULE"), &"TacticalNoteLabel"))
	_heading_line(side, tr("ENDLESS_ROOMS_LEGEND"))
	for room in EndlessOpsRun.CATALOG.rooms:
		_icon_line(side, room.icon, tr(room.name_key) + " · " + tr(room.name_key + "_INFO"))
	_heading_line(side, tr("ENDLESS_BOSSES_LEGEND"))
	for boss in EndlessOpsRun.CATALOG.bosses:
		_icon_line(side, boss.icon, tr(boss.name_key) + " · " + tr(boss.description_key))


func _heading_line(column: VBoxContainer, text: String) -> void:
	var spacer: Control = Control.new()
	spacer.custom_minimum_size.y = SECTION_GAP
	column.add_child(spacer)
	column.add_child(_label(text, &"TacticalBodyLabel"))


func _icon_line(column: VBoxContainer, icon: Texture2D, text: String, extra: Control = null) -> void:
	var line: HBoxContainer = HBoxContainer.new()
	line.add_theme_constant_override(&"separation", LINE_GAP)
	if icon != null:
		line.add_child(TacticalList.icon_rect(icon))
	var label: Label = _label(text, &"TacticalNoteLabel")
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(label)
	if extra != null:
		extra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(extra)
	column.add_child(line)


func _details(column: VBoxContainer) -> void:
	column.add_child(_label(tr("ENDLESS_RUN_STATUS").format({"seed": run.seed_value, "health": roundi(run.health), "max": roundi(run.maximum_health()), "rooms": run.visited.size(), "total": EndlessOpsRun.CATALOG.steps, "time": ChallengeMode.format_time(run.ticks * Ticks.DELTA)}), &"TacticalBodyLabel"))
	var boss: EndlessOpsBoss = run.boss_data()
	if boss != null:
		_heading_line(column, tr("ENDLESS_FINAL_BOSS"))
		_icon_line(column, boss.icon, tr(boss.name_key) + "\n" + tr(boss.description_key))
	_heading_line(column, tr("ENDLESS_MODIFIERS"))
	for index in run.modifiers:
		var modifier: EndlessOpsModifier = EndlessOpsRun.CATALOG.modifiers[index]
		_icon_line(column, modifier.icon, tr(modifier.name_key) + "\n" + tr(modifier.description_key))
	_heading_line(column, tr("ENDLESS_PASSIVES"))
	var any: bool = false
	for index in run.levels.size():
		if run.levels[index] > 0:
			var upgrade: EndlessOpsUpgrade = EndlessOpsRun.CATALOG.upgrades[index]
			_icon_line(column, upgrade.icon, tr(upgrade.name_key), LevelPips.new(run.levels[index], upgrade.limit))
			any = true
	if not any:
		column.add_child(_label(tr("ENDLESS_NO_PASSIVES"), &"TacticalNoteLabel"))
	if not run.allies.is_empty() or not run.powers.is_empty():
		_heading_line(column, tr("ENDLESS_COMPANY"))
		var recruit: EndlessOpsEvent = _event_of(EndlessOpsEvent.Kind.RECRUIT)
		var gift: EndlessOpsEvent = _event_of(EndlessOpsEvent.Kind.POWER)
		for id in run.allies:
			var role: BlasterOpsAllyData = EndlessOpsBuilder.ally_role(id)
			_icon_line(column, recruit.icon if recruit != null else null, tr(role.name_key) if role != null else String(id))
		for id in run.powers:
			var power: BlasterOpsPowerData = EndlessOpsBuilder.event_power(id)
			_icon_line(column, gift.icon if gift != null else null, tr(power.power.name_key) if power != null else String(id))
	if run.phase in [EndlessOpsRun.Phase.ROUTE, EndlessOpsRun.Phase.UPGRADE]:
		if not run.tutorial:
			var save_button: Button = Button.new()
			save_button.text = tr("ENDLESS_SAVE")
			save_button.pressed.connect(_save)
			column.add_child(save_button)
		var leave: Button = Button.new()
		leave.text = tr("ENDLESS_ABANDON")
		leave.pressed.connect(_abandon)
		column.add_child(leave)
		column.add_child(_label(tr("ENDLESS_T_ROUTE" if run.tutorial and run.phase == EndlessOpsRun.Phase.ROUTE else "ENDLESS_T_UPGRADE" if run.tutorial else "ENDLESS_SAVE_RULE"), &"TacticalNoteLabel"))


func _event_of(kind: EndlessOpsEvent.Kind) -> EndlessOpsEvent:
	for event in EndlessOpsRun.CATALOG.events:
		if event.kind == kind:
			return event
	return null


func _upgrades(column: VBoxContainer) -> void:
	if run.secret_upgrade >= 0:
		var found: EndlessOpsUpgrade = EndlessOpsRun.CATALOG.upgrades[run.secret_upgrade]
		_icon_line(column, found.icon, tr("ENDLESS_SECRET_REWARD") % tr(found.name_key))
	_menu = _list(column)
	for index in run.offers:
		var upgrade: EndlessOpsUpgrade = EndlessOpsRun.CATALOG.upgrades[index]
		_menu.add_icon_row(StringName(str(index)), upgrade.icon, tr("ENDLESS_LEVEL").format({"name": tr(upgrade.name_key), "level": run.levels[index], "max": upgrade.limit}), LevelPips.new(run.levels[index], upgrade.limit))
	for index in run.offers:
		var upgrade: EndlessOpsUpgrade = EndlessOpsRun.CATALOG.upgrades[index]
		_icon_line(column, upgrade.icon, tr(upgrade.name_key) + "\n" + tr(run.upgrade_description(index)))


func _events(column: VBoxContainer) -> void:
	_menu = _list(column)
	for index in run.event_offers:
		var event: EndlessOpsEvent = EndlessOpsRun.CATALOG.events[index]
		_menu.add_icon_row(StringName("event_%d" % index), event.icon, _event_title(index))
	_menu.add_item(&"skip", tr("ENDLESS_EV_SKIP"))
	for index in run.event_offers:
		var event: EndlessOpsEvent = EndlessOpsRun.CATALOG.events[index]
		_icon_line(column, event.icon, _event_title(index) + "\n" + tr(event.description_key))


func _event_title(index: int) -> String:
	var event: EndlessOpsEvent = EndlessOpsRun.CATALOG.events[index]
	var choice: Dictionary = run.event_choice(index)
	if choice.has("ally"):
		var role: BlasterOpsAllyData = EndlessOpsBuilder.ally_role(choice.ally)
		return tr(event.name_key) + " · " + tr(role.name_key)
	if choice.has("power"):
		var power: BlasterOpsPowerData = EndlessOpsBuilder.event_power(choice.power)
		return tr(event.name_key) + " · " + tr(power.power.name_key)
	return tr(event.name_key)


func _result(column: VBoxContainer) -> void:
	_instruction.text = tr("ENDLESS_T_DONE" if run.tutorial and run.phase == EndlessOpsRun.Phase.WON else "ENDLESS_WON" if run.phase == EndlessOpsRun.Phase.WON else "ENDLESS_LOST")
	_menu = _list(column)
	_menu.add_item(&"home", tr("ENDLESS_RETURN"))
	if not run.tutorial:
		for index in run.reward_indices():
			column.add_child(_label(tr(EndlessOpsRun.CATALOG.rewards[index].name_key), &"TacticalBodyLabel"))


func _choose(id: StringName) -> void:
	if run != null and run.phase == EndlessOpsRun.Phase.EVENT:
		var picked: int = -1 if id == &"skip" else String(id).trim_prefix("event_").to_int()
		if run.choose_event(picked):
			_refresh()
		return
	if run != null and run.phase == EndlessOpsRun.Phase.UPGRADE:
		if run.choose_upgrade(String(id).to_int()):
			_refresh()
		return
	match id:
		&"tutorial", &"new":
			var guided: bool = id == &"tutorial"
			run = EndlessOpsRun.new(int(_seed.value), guided)
			if not guided:
				if EndlessOpsCheckpoint.consume(checkpoint_path) != OK:
					_status.text = tr("ENDLESS_SAVE_ERROR")
					run = null
					return
				run.character_id = InfiltrationMode.look_character().id
				run.weapon_id = InfiltrationMode.look_weapon()
				run.costume = InfiltrationMode.look_costume(InfiltrationMode.look_character())
				run.blade = InfiltrationMode.look_blade(InfiltrationMode.look_character())
			_refresh()
		&"resume":
			run = EndlessOpsCheckpoint.load_run(checkpoint_path)
			_refresh()
		&"back":
			SceneRouter.change(&"operations", {"mission": &"endless"})
		&"home":
			run = null
			_refresh()


func _highlight_room(index: int) -> void:
	var node: Dictionary = run.nodes[index]
	var room: EndlessOpsRoom = EndlessOpsRun.CATALOG.rooms[node.room]
	var state: String = tr("ENDLESS_ROOM_AVAILABLE" if run.reachable(index) else "ENDLESS_ROOM_VISITED" if index in run.visited else "ENDLESS_ROOM_LATER")
	var about: String = tr("ENDLESS_EVENT_%d" % node.event) if room.kind == EndlessOpsRoom.Kind.EVENT and run.tutorial else tr(room.name_key + "_INFO")
	if room.kind == EndlessOpsRoom.Kind.BOSS and run.boss_data() != null:
		about = tr(run.boss_data().name_key) + " · " + tr(run.boss_data().description_key)
	elif room.kind not in [EndlessOpsRoom.Kind.REST, EndlessOpsRoom.Kind.EVENT]:
		about += " · " + tr("ENDLESS_SHAPE_%d" % int(node.get("shape", 0)))
	_status.text = about + ". " + state


func _enter(index: int) -> void:
	if not run.reachable(index):
		return
	if not run.tutorial and EndlessOpsCheckpoint.consume(checkpoint_path) != OK:
		_status.text = tr("ENDLESS_SAVE_ERROR")
		return
	if run.enter(index):
		SceneRouter.change(&"endless_room", {"mode": EndlessOpsMode.new(run, checkpoint_path)})


func _abandon() -> void:
	if not run.tutorial and EndlessOpsCheckpoint.consume(checkpoint_path) != OK:
		_status.text = tr("ENDLESS_SAVE_ERROR")
		return
	run = null
	_refresh()


func _save() -> void:
	if EndlessOpsCheckpoint.save_run(run, checkpoint_path) != OK:
		_status.text = tr("ENDLESS_SAVE_ERROR")
		return
	SceneRouter.change(&"endless_operations", {"checkpoint_path": checkpoint_path})


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		if run == null:
			_choose(&"back")
		elif run.phase not in [EndlessOpsRun.Phase.ROUTE, EndlessOpsRun.Phase.UPGRADE, EndlessOpsRun.Phase.EVENT] or run.tutorial:
			run = null
			_refresh()
		else:
			_status.text = tr("ENDLESS_EXIT_HINT")


func _exit_tree() -> void:
	InfiltrationBindings.uninstall()
