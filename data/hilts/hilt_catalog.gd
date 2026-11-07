class_name HiltCatalog
extends Resource

@export var designs: Array[HiltDesign] = []


func design_for(character_id: StringName) -> HiltDesign:
	for design in designs:
		if design.id == character_id:
			return design
	return null
