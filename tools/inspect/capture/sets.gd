extends RefCounted

const GROUPS: Dictionary = {
	"P18": ["guardian", "elder", "foretold", "holster", "shadow", "awakened_shadow", "bastion", "forge", "mirror", "sovereign", "lance", "echo", "ember", "heron", "wasp", "reaper", "corsair", "lynx"],
	"P6": ["wasp", "guardian", "shadow", "bastion", "heron", "forge"],
	"PA": ["guardian", "mirror", "corsair", "lynx", "holster", "bastion", "forge", "awakened_shadow", "wasp", "ember", "reaper", "lance"],
	"PS": ["wasp", "heron", "lynx", "forge", "awakened_shadow", "bastion"],
	"PP": ["protagonist_technique", "protagonist_fury", "protagonist_flight", "protagonist_holster", "protagonist_pair", "protagonist_colossus"],
}
const PROTAGONIST_PREFIX: String = "protagonist_"
const PROTAGONIST_NAME: String = "Iria"


static func expand(items: PackedStringArray) -> PackedStringArray:
	var ids: PackedStringArray = []
	for item in items:
		var names: Array = GROUPS.get(item, [item])
		for name: String in names:
			if not ids.has(name):
				ids.append(name)
	return ids


static func is_protagonist(id: String) -> bool:
	return id.begins_with(PROTAGONIST_PREFIX) and style_index(id) >= 0


static func style_index(id: String) -> int:
	var styles: Array = StoryCampaign.CAMPAIGN.styles
	for index in styles.size():
		if String(styles[index].id) == id.trim_prefix(PROTAGONIST_PREFIX):
			return index
	return -1


static func exists(id: String) -> bool:
	return is_protagonist(id) or ResourceLoader.exists(CharacterRoster.path(StringName(id)))


static func character(id: String) -> CharacterData:
	if is_protagonist(id):
		return StoryCampaign.create(PROTAGONIST_NAME, 0, style_index(id), 0, 0, 1).protagonist()
	return CharacterRoster.character(StringName(id))
