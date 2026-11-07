extends Control

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const MARGIN: float = 44.0
const GAP: int = 20
const SIDE_WIDTH: float = 530.0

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
	_instruction.text = tr("ENDLESS_CHOOSE_UPGRADE" if run.phase == EndlessOpsRun.Phase.UPGRADE else "ENDLESS_CHOOSE_ROUTE")
	if run.phase == EndlessOpsRun.Phase.ROUTE:
		var route: EndlessOpsRoute = EndlessOpsRoute.new()
		route.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_body.add_child(route)
		route.room_chosen.connect(_enter)
		route.room_highlighted.connect(_highlight_room)
		route.show_run(run)
	elif run.phase == EndlessOpsRun.Phase.UPGRADE:
		_upgrades(_panel())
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


func _details(column: VBoxContainer) -> void:
	column.add_child(_label(tr("ENDLESS_RUN_STATUS").format({"seed": run.seed_value, "health": roundi(run.health), "max": roundi(run.maximum_health()), "rooms": run.visited.size(), "total": EndlessOpsRun.CATALOG.steps, "time": ChallengeMode.format_time(run.ticks * Ticks.DELTA)}), &"TacticalBodyLabel"))
	for index in run.modifiers:
		var modifier: EndlessOpsModifier = EndlessOpsRun.CATALOG.modifiers[index]
		column.add_child(_label(tr(modifier.name_key) + "\n" + tr(modifier.description_key), &"TacticalNoteLabel"))
	var lines: PackedStringArray = []
	for index in run.levels.size():
		if run.levels[index] > 0:
			lines.append(tr("ENDLESS_LEVEL").format({"name": tr(EndlessOpsRun.CATALOG.upgrades[index].name_key), "level": run.levels[index], "max": EndlessOpsRun.CATALOG.upgrades[index].limit}))
	column.add_child(_label("\n".join(lines), &"TacticalNoteLabel"))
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


func _upgrades(column: VBoxContainer) -> void:
	_menu = _list(column)
	for index in run.offers:
		var upgrade: EndlessOpsUpgrade = EndlessOpsRun.CATALOG.upgrades[index]
		_menu.add_item(StringName(str(index)), tr("ENDLESS_LEVEL").format({"name": tr(upgrade.name_key), "level": run.levels[index], "max": upgrade.limit}))
		column.add_child(_label(tr(upgrade.name_key) + "\n" + tr(run.upgrade_description(index)), &"TacticalBodyLabel"))


func _result(column: VBoxContainer) -> void:
	_instruction.text = tr("ENDLESS_T_DONE" if run.tutorial and run.phase == EndlessOpsRun.Phase.WON else "ENDLESS_WON" if run.phase == EndlessOpsRun.Phase.WON else "ENDLESS_LOST")
	_menu = _list(column)
	_menu.add_item(&"home", tr("ENDLESS_RETURN"))
	if not run.tutorial:
		for index in run.reward_indices():
			column.add_child(_label(tr(EndlessOpsRun.CATALOG.rewards[index].name_key), &"TacticalBodyLabel"))


func _choose(id: StringName) -> void:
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
	_status.text = tr("ENDLESS_EVENT_%d" % node.event) if room.kind == EndlessOpsRoom.Kind.EVENT else tr("ENDLESS_ROOM_AVAILABLE" if run.reachable(index) else "ENDLESS_ROOM_VISITED" if index in run.visited else "ENDLESS_ROOM_LATER")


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
		elif run.phase not in [EndlessOpsRun.Phase.ROUTE, EndlessOpsRun.Phase.UPGRADE] or run.tutorial:
			run = null
			_refresh()
		else:
			_status.text = tr("ENDLESS_EXIT_HINT")


func _exit_tree() -> void:
	InfiltrationBindings.uninstall()
