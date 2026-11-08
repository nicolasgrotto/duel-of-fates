class_name TouchActionBar
extends HBoxContainer

const CHIP_GAP: int = 16
const CHIP_TYPE: StringName = &"TacticalHudChip"
const LABEL_TYPE: StringName = &"TouchButtonLabel"
const CHIP_MIN_SIZE: Vector2 = Vector2(120.0, 72.0)

var _entries: Array = []


func _ready() -> void:
	add_theme_constant_override(&"separation", CHIP_GAP)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	InputDevice.touch_active_changed.connect(_on_touch_changed)
	_on_touch_changed(InputDevice.is_touch_active())


func set_actions(entries: Array) -> void:
	_entries = entries
	for child in get_children():
		remove_child(child)
		child.queue_free()
	for entry in entries:
		add_child(make_chip(entry["action"], entry["text"]))


static func make_chip(action: StringName, text: String) -> PanelContainer:
	var chip: PanelContainer = PanelContainer.new()
	chip.theme_type_variation = CHIP_TYPE
	chip.mouse_filter = Control.MOUSE_FILTER_STOP
	chip.custom_minimum_size = CHIP_MIN_SIZE
	var label: Label = Label.new()
	label.theme_type_variation = LABEL_TYPE
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(label)
	chip.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			chip.accept_event()
			TouchLayer.sink().tap(action))
	return chip


func _on_touch_changed(active: bool) -> void:
	visible = active


func dock_bottom(distance: float) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_top = -distance
	offset_bottom = -distance


static func entry(action: StringName, text: String) -> Dictionary:
	return {"action": action, "text": text}
