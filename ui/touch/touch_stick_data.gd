class_name TouchStickData
extends Resource

@export var id: StringName
@export var zone: Rect2 = Rect2(0.0, 0.25, 0.5, 0.75)
@export var rest_anchor: Vector2 = Vector2(0.0, 1.0)
@export var rest_offset: Vector2 = Vector2(260.0, -240.0)
@export var radius: float = 150.0
@export var knob_radius: float = 56.0
@export var deadzone: float = 0.25
@export var analog: bool = false
@export var press_threshold: float = 0.5
@export var left_action: StringName = &""
@export var right_action: StringName = &""
@export var up_action: StringName = &""
@export var down_action: StringName = &""
@export var fire_action: StringName = &""
@export var fire_threshold: float = 0.6
