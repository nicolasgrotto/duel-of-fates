class_name StoryStyleData
extends Resource

const OVERRIDES: Array[StringName] = [
	&"combat_style", &"weapon", &"family", &"technique_forward", &"technique_back", &"technique_air",
]

@export var id: StringName
@export var character: CharacterData
@export var combat_style: CombatStyleData
@export var weapon: WeaponData
@export var family: MotionFamily
@export var body_art: FighterArt
@export var technique_forward: MoveData
@export var technique_back: MoveData
@export var technique_air: MoveData


func base_character() -> CharacterData:
	if not _overrides_anything():
		return character
	var resolved: CharacterData = character.duplicate() as CharacterData
	for field in OVERRIDES:
		if get(field) != null:
			resolved.set(field, get(field))
	if body_art != null:
		resolved.art = body_art
	return resolved


func _overrides_anything() -> bool:
	return body_art != null or OVERRIDES.any(func(field: StringName) -> bool: return get(field) != null)
