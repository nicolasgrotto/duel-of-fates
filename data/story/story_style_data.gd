class_name StoryStyleData
extends Resource

const OVERRIDES: Array[StringName] = [
	&"combat_style", &"weapon", &"family", &"technique_forward", &"technique_back", &"technique_air",
]

@export var id: StringName
@export var name_key: String
@export var character: CharacterData
@export var combat_style: CombatStyleData
@export var weapon: WeaponData
@export var family: MotionFamily
@export var body_art: FighterArt
@export var technique_forward: MoveData
@export var technique_back: MoveData
@export var technique_air: MoveData
@export var ability_source: CharacterData
@export var uses_blaster: bool = false
@export var starting_blaster: BlasterData


func base_character() -> CharacterData:
	if not _overrides_anything():
		return character
	var resolved: CharacterData = character.duplicate() as CharacterData
	for field in OVERRIDES:
		if get(field) != null:
			resolved.set(field, get(field))
	if body_art != null:
		resolved.art = body_art
	if ability_source != null:
		resolved.ability = ability_source.ability
		resolved.ability_key = ability_source.ability_key
	return resolved


func _overrides_anything() -> bool:
	return body_art != null or ability_source != null or OVERRIDES.any(func(field: StringName) -> bool: return get(field) != null)
