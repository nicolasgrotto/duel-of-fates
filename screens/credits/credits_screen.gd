extends Control

const TITLE_TOP: float = 120.0
const TABLE_TOP: float = 260.0
const COLUMN_GAP: int = 64
const ROW_GAP: int = 22
const VALUE_WIDTH: float = 900.0
const NOTICE_WIDTH: float = 1200.0
const NOTICE_GAP: float = 48.0
const FOOTER_MARGIN: float = 36.0
const ROWS: PackedStringArray = ["CREATION", "ART", "MUSIC", "FONT", "ENGINE"]


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var title: Label = Label.new()
	title.theme_type_variation = &"ScreenTitleLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = TITLE_TOP
	title.text = tr("CREDITS_TITLE")
	add_child(title)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	center.offset_top = TABLE_TOP
	add_child(center)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override(&"separation", int(NOTICE_GAP))
	center.add_child(column)
	column.add_child(_table())
	column.add_child(_notice())
	var footer: Label = Label.new()
	footer.theme_type_variation = &"HintLabel"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_top = -FOOTER_MARGIN - 30.0
	footer.offset_bottom = -FOOTER_MARGIN
	footer.text = ControlHints.hint(&"ui_cancel", "HINT_BACK")
	add_child(footer)


func _table() -> GridContainer:
	var table: GridContainer = GridContainer.new()
	table.columns = 2
	table.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	table.add_theme_constant_override(&"h_separation", COLUMN_GAP)
	table.add_theme_constant_override(&"v_separation", ROW_GAP)
	for row in ROWS:
		var role: Label = _cell(tr("CREDITS_ROLE_" + row), &"MenuItemLabel", HORIZONTAL_ALIGNMENT_RIGHT)
		role.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		table.add_child(role)
		var value: Label = _cell(tr("CREDITS_VALUE_" + row), &"MenuItemSelectedLabel", HORIZONTAL_ALIGNMENT_LEFT)
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		value.custom_minimum_size.x = VALUE_WIDTH
		table.add_child(value)
	return table


func _notice() -> Label:
	var notice: Label = _cell(tr("CREDITS_NOTICE"), &"HintLabel", HORIZONTAL_ALIGNMENT_CENTER)
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.custom_minimum_size.x = NOTICE_WIDTH
	return notice


func _cell(text: String, variation: StringName, alignment: HorizontalAlignment) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.theme_type_variation = variation
	label.horizontal_alignment = alignment
	return label


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		SceneRouter.change(&"menu", {"group": &"extras", "focus": &"credits"})
