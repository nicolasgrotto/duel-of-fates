class_name TouchButtonData
extends Resource

enum Glyph { LABEL, PAUSE }

@export var id: StringName
@export var label_key: String = ""
@export var glyph: Glyph = Glyph.LABEL
@export var actions: Array[StringName] = []
@export var anchor: Vector2 = Vector2.ONE
@export var offset: Vector2 = Vector2.ZERO
@export var diameter: float = 104.0
@export var visible_when: StringName = &""
@export var lit_when: StringName = &""
