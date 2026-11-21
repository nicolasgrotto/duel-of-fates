class_name ProtagonistPortrait
extends Resource

const HIDES_HAIR: PackedStringArray = ["hood"]
const HIDES_BEARD: PackedStringArray = ["mask"]
const TRIMS_LONG_BEARD: PackedStringArray = ["collar", "neckerchief"]
const HAIR: String = "hair"
const BEARD: String = "beard"
const LONG_BEARD: String = "long_beard"

@export var base: Texture2D
@export var outfits: Dictionary[StringName, Texture2D] = {}
@export var hair_styles: Dictionary[String, Texture2D] = {}
@export var beards: Dictionary[String, Texture2D] = {}
@export var occlusion: Dictionary[StringName, PackedStringArray] = {}
@export var trimmed_beards: Dictionary[String, String] = {}


static func occlusion_for(parts: PackedStringArray) -> PackedStringArray:
	var hidden: PackedStringArray = []
	for part in parts:
		if HIDES_HAIR.has(part) and not hidden.has(HAIR):
			hidden.append(HAIR)
		if HIDES_BEARD.has(part) and not hidden.has(BEARD):
			hidden.append(BEARD)
		if TRIMS_LONG_BEARD.has(part) and not hidden.has(LONG_BEARD):
			hidden.append(LONG_BEARD)
	return hidden


func outfit_texture(outfit: CostumeData) -> Texture2D:
	return outfits.get(outfit.id)


func hair_texture(outfit: CostumeData, style: String) -> Texture2D:
	if style.is_empty() or _hidden(outfit).has(HAIR):
		return null
	return hair_styles.get(style)


func beard_texture(outfit: CostumeData, style: String) -> Texture2D:
	var hidden: PackedStringArray = _hidden(outfit)
	if style.is_empty() or hidden.has(BEARD):
		return null
	if hidden.has(LONG_BEARD) and trimmed_beards.has(style):
		return beards.get(trimmed_beards[style])
	return beards.get(style)


func _hidden(outfit: CostumeData) -> PackedStringArray:
	return occlusion.get(outfit.id, PackedStringArray())
