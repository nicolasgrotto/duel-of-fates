class_name TapToAccept
extends Control

signal tapped(point: Vector2)

var auto_accept: bool = true


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		tapped.emit(get_global_mouse_position())
		if auto_accept:
			TouchLayer.sink().tap(&"ui_accept")
