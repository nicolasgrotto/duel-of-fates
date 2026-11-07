class_name EndlessOpsRoute
extends Control

signal room_chosen(index: int)
signal room_highlighted(index: int)

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const GAP: int = 22
const ICON_WIDTH: int = 48

var _grid: GridContainer
var _buttons: Array[Button] = []
var _run: EndlessOpsRun


func show_run(run: EndlessOpsRun) -> void:
	_run = run
	_grid = GridContainer.new()
	_grid.columns = EndlessOpsRun.CATALOG.columns
	_grid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_grid.add_theme_constant_override(&"h_separation", GAP)
	_grid.add_theme_constant_override(&"v_separation", GAP)
	add_child(_grid)
	var first: Button
	for index in run.nodes.size():
		var node: Dictionary = run.nodes[index]
		var room: EndlessOpsRoom = EndlessOpsRun.CATALOG.rooms[node.room]
		var chunk: EndlessOpsChunk = EndlessOpsRun.CATALOG.chunks[node.chunk]
		var button: Button = Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button.text = tr("ENDLESS_NODE_VISITED" if index in run.visited else "ENDLESS_NODE").format({"step": node.step + 1, "room": tr(room.name_key), "chunk": tr(chunk.name_key)})
		button.disabled = not run.reachable(index)
		button.tooltip_text = tr(room.name_key + "_INFO")
		button.icon = room.icon
		if room.kind == EndlessOpsRoom.Kind.BOSS and run.boss_data() != null:
			button.icon = run.boss_data().icon
			button.text = tr("ENDLESS_NODE").format({"step": node.step + 1, "room": tr(run.boss_data().name_key), "chunk": tr(chunk.name_key)})
		button.expand_icon = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_constant_override(&"icon_max_width", ICON_WIDTH)
		button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for style in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
			button.add_theme_stylebox_override(style, get_theme_stylebox(&"panel", &"TacticalRowSelected" if style in [&"focus", &"hover"] or index in run.visited else &"TacticalRow"))
		button.add_theme_font_size_override(&"font_size", get_theme_font_size(&"font_size", &"TacticalNoteLabel"))
		button.add_theme_color_override(&"font_color", PALETTE.text)
		button.add_theme_color_override(&"font_disabled_color", PALETTE.menu_blade_a if index in run.visited else PALETTE.tactical_dim)
		button.pressed.connect(_choose.bind(index))
		button.focus_entered.connect(_highlight.bind(index))
		button.mouse_entered.connect(_highlight.bind(index))
		_grid.add_child(button)
		_buttons.append(button)
		if first == null and not button.disabled:
			first = button
	if first != null:
		first.grab_focus.call_deferred()
	queue_redraw()
	_grid.resized.connect(queue_redraw)


func _highlight(index: int) -> void:
	room_highlighted.emit(index)


func _choose(index: int) -> void:
	room_chosen.emit(index)


func _draw() -> void:
	if _run == null:
		return
	var columns: int = EndlessOpsRun.CATALOG.columns
	for index in _buttons.size() - columns:
		for column in columns:
			var next: int = (index / columns + 1) * columns + column
			if absi(index % columns - column) > 1:
				continue
			var a: Rect2 = _buttons[index].get_rect()
			var b: Rect2 = _buttons[next].get_rect()
			draw_line(a.get_center() + Vector2(0, a.size.y * 0.5), b.get_center() - Vector2(0, b.size.y * 0.5), PALETTE.menu_blade_a if index in _run.visited and next in _run.visited else PALETTE.tactical_line_strong, 2.0)
