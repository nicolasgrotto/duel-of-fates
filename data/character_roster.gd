class_name CharacterRoster
extends RefCounted

const DUEL_CAST: Array[StringName] = [
	&"guardian", &"shadow", &"bastion", &"wasp", &"mirror", &"lance", &"ember", &"forge", &"heron", &"reaper", &"echo", &"corsair", &"lynx",
]
const SECRET_CAST: Array[StringName] = [&"sovereign", &"elder", &"foretold"]
const IDS: Array[StringName] = DUEL_CAST + SECRET_CAST
const VARIANTS: Array[StringName] = [&"awakened_shadow", &"foretold_eclipse"]
const PATH: String = "res://data/characters/%s/%s.tres"


static func path(id: StringName) -> String:
	return PATH % [id, id]


static func character(id: StringName) -> CharacterData:
	return CharacterResolver.resolve(source(id))


static func source(id: StringName) -> CharacterData:
	return load(path(id)) as CharacterData
