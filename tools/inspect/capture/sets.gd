extends RefCounted

const GROUPS: Dictionary = {
	"P18": ["guardian", "elder", "foretold", "holster", "shadow", "awakened_shadow", "bastion", "forge", "mirror", "sovereign", "lance", "echo", "ember", "heron", "wasp", "reaper", "corsair", "lynx"],
	"P6": ["wasp", "guardian", "shadow", "bastion", "heron", "forge"],
	"PA": ["guardian", "mirror", "corsair", "lynx", "holster", "bastion", "forge", "awakened_shadow", "wasp", "ember", "reaper", "lance"],
	"PS": ["wasp", "heron", "lynx", "forge", "awakened_shadow", "bastion"],
}


static func expand(items: PackedStringArray) -> PackedStringArray:
	var ids: PackedStringArray = []
	for item in items:
		var names: Array = GROUPS.get(item, [item])
		for name: String in names:
			if not ids.has(name):
				ids.append(name)
	return ids
