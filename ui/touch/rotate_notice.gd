class_name RotateNotice
extends ColorRect

const PALETTE: UiPalette = preload("res://ui/palette.tres")
const TEXT_MARGIN: float = 120.0

var _label: Label


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	color = PALETTE.background
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_label = Label.new()
	_label.theme_type_variation = &"TitleLabel"
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label.offset_left = TEXT_MARGIN
	_label.offset_right = -TEXT_MARGIN
	add_child(_label)


func refresh(viewport_size: Vector2, touch_hardware: bool) -> bool:
	var wanted: bool = touch_hardware and is_portrait(viewport_size)
	if wanted and not visible:
		_label.text = tr("TOUCH_ROTATE")
	visible = wanted
	return wanted


static func is_portrait(viewport_size: Vector2) -> bool:
	return viewport_size.x < viewport_size.y
