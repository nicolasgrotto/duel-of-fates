class_name CanonicalState
extends RefCounted

const FLOAT_FORMAT: String = "%.9f"
const SEPARATOR: String = " = "
const DIFF_LIMIT: int = 20
const ID_RESOURCES: Array[String] = ["CharacterData", "MoveData"]
const VALUE_RESOURCES: Array[String] = ["MoveData"]
const TYPE_KEY: String = "@type"
const MAX_DEPTH: int = 6


static func of_match(sim: MatchSimulation) -> String:
	return serialize(sim.capture())


static func of_resource(resource: Resource) -> String:
	return serialize(_inline(resource, MAX_DEPTH))


static func serialize(value: Variant) -> String:
	var lines: PackedStringArray = []
	_write("", value, lines)
	return "\n".join(lines) + "\n"


static func digest(text: String) -> String:
	return text.sha256_text()


static func diff(expected: String, actual: String, limit: int = DIFF_LIMIT) -> String:
	var before: Dictionary = _entries(expected)
	var after: Dictionary = _entries(actual)
	var report: PackedStringArray = []
	for path in before:
		if not after.has(path):
			report.append("%s: missing, expected %s" % [path, before[path]])
		elif after[path] != before[path]:
			report.append("%s: expected %s, got %s" % [path, before[path], after[path]])
	for path in after:
		if not before.has(path):
			report.append("%s: unexpected %s" % [path, after[path]])
	if report.is_empty():
		return ""
	var shown: PackedStringArray = report.slice(0, limit)
	if report.size() > limit:
		shown.append("... %d more" % (report.size() - limit))
	return "%d differences\n%s" % [report.size(), "\n".join(shown)]


static func resource_id(resource: Resource) -> String:
	var type_name: String = _type_name(resource)
	if type_name in ID_RESOURCES or resource.resource_path.is_empty():
		var id: Variant = resource.get("id")
		if id != null and str(id) != "":
			return "%s:%s" % [type_name, id]
	if not resource.resource_path.is_empty():
		return resource.resource_path
	return "%s:<unsaved>" % type_name


static func _inline(resource: Resource, depth: int) -> Dictionary:
	var tree: Dictionary = {TYPE_KEY: _type_name(resource)}
	for property in resource.get_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and property["usage"] & PROPERTY_USAGE_STORAGE:
			tree[property["name"]] = _expand(resource.get(property["name"]), depth - 1)
	return tree


static func _expand(value: Variant, depth: int) -> Variant:
	if value is Resource and depth > 0 and (_owns_no_file(value) or _type_name(value) in VALUE_RESOURCES):
		return _inline(value, depth)
	if value is Array:
		return value.map(func(item: Variant) -> Variant: return _expand(item, depth))
	return value


static func _owns_no_file(resource: Resource) -> bool:
	return resource.get_script() != null and (resource.resource_path.is_empty() or resource.resource_path.contains("::"))


static func _write(path: String, value: Variant, lines: PackedStringArray) -> void:
	match typeof(value):
		TYPE_DICTIONARY:
			_write_dictionary(path, value, lines)
		TYPE_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY, TYPE_PACKED_STRING_ARRAY, TYPE_PACKED_VECTOR2_ARRAY, TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_COLOR_ARRAY:
			_write_array(path, value, lines)
		_:
			lines.append(path + SEPARATOR + _leaf(value))


static func _write_dictionary(path: String, dictionary: Dictionary, lines: PackedStringArray) -> void:
	if dictionary.is_empty():
		lines.append(path + SEPARATOR + "{}")
		return
	var keys: Array = dictionary.keys()
	keys.sort_custom(func(a: Variant, b: Variant) -> bool: return str(a) < str(b))
	for key in keys:
		_write(_join(path, str(key)), dictionary[key], lines)


static func _write_array(path: String, items: Variant, lines: PackedStringArray) -> void:
	if items.is_empty():
		lines.append(path + SEPARATOR + "[]")
		return
	for i in items.size():
		_write(_join(path, str(i)), items[i], lines)


static func _join(path: String, key: String) -> String:
	return key if path.is_empty() else path + "." + key


static func _leaf(value: Variant) -> String:
	match typeof(value):
		TYPE_NIL:
			return "null"
		TYPE_BOOL:
			return "true" if value else "false"
		TYPE_INT:
			return str(value)
		TYPE_FLOAT:
			return _number(value)
		TYPE_STRING, TYPE_STRING_NAME:
			return "\"%s\"" % str(value).c_escape()
		TYPE_VECTOR2:
			return "(%s, %s)" % [_number(value.x), _number(value.y)]
		TYPE_COLOR:
			return "rgba(%s, %s, %s, %s)" % [_number(value.r), _number(value.g), _number(value.b), _number(value.a)]
		TYPE_OBJECT:
			return _object(value)
	return var_to_str(value)


static func _number(value: float) -> String:
	if is_nan(value):
		return "nan"
	if is_inf(value):
		return "inf" if value > 0.0 else "-inf"
	return FLOAT_FORMAT % value


static func _object(value: Object) -> String:
	if value == null:
		return "null"
	if value is Resource:
		return "@" + resource_id(value)
	return "<%s>" % value.get_class()


static func _type_name(resource: Resource) -> String:
	var script: Script = resource.get_script()
	if script != null and script.get_global_name() != &"":
		return script.get_global_name()
	return resource.get_class()


static func _entries(text: String) -> Dictionary:
	var entries: Dictionary = {}
	for line in text.split("\n", false):
		var cut: int = line.find(SEPARATOR)
		if cut < 0:
			entries[line] = ""
		else:
			entries[line.substr(0, cut)] = line.substr(cut + SEPARATOR.length())
	return entries
