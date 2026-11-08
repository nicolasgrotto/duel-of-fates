class_name TouchReadabilityData
extends Resource

@export var font_sizes: Dictionary = {}


func apply(theme: Theme, active: bool, originals: Dictionary) -> void:
	for type in font_sizes:
		if not originals.has(type):
			originals[type] = theme.get_font_size(&"font_size", type)
		theme.set_font_size(&"font_size", type, font_sizes[type] if active else originals[type])
