extends RefCounted


static func collect(rig: FighterRig, canvas: Transform2D) -> Dictionary:
	var layout: Dictionary = {"sprites": [], "cloths": [], "hilt": {}, "bones": {}}
	var order: Array[int] = [0]
	_collect(rig, canvas, layout, order)
	var hilt: HiltView = rig._hilt
	var hilt_transform: Transform2D = canvas * hilt.get_global_transform()
	layout["hilt"] = {"from": _pair(hilt_transform * hilt.geometry.hilt_from), "to": _pair(hilt_transform * hilt.geometry.hilt_to), "z": _absolute_z(hilt)}
	for bone_name in rig._bones:
		var bone: Bone2D = rig._bones[bone_name]
		layout["bones"][bone_name] = {"at": _pair(canvas * bone.global_position), "angle": bone.global_rotation}
	layout["facing"] = signf(rig.global_transform.x.x)
	return layout


static func _collect(node: Node, canvas: Transform2D, layout: Dictionary, order: Array[int]) -> void:
	for child in node.get_children():
		order[0] += 1
		if child is Sprite2D and (child as Sprite2D).is_visible_in_tree() and child.get_parent() is Bone2D:
			_add_sprite(child as Sprite2D, canvas, layout, order[0])
		elif child is ClothStrip and (child as ClothStrip).is_visible_in_tree():
			_add_cloth(child as ClothStrip, canvas, layout, order[0])
		_collect(child, canvas, layout, order)


static func _add_sprite(sprite: Sprite2D, canvas: Transform2D, layout: Dictionary, order: int) -> void:
	var texel: Transform2D = canvas * sprite.get_global_transform() * Transform2D(0.0, sprite.offset)
	var path: String = _texture_path(sprite.texture)
	layout["sprites"].append({
		"bone": String(sprite.get_parent().name),
		"part": path.get_file().get_basename(),
		"texture": path,
		"size": [sprite.texture.get_width(), sprite.texture.get_height()],
		"x": _pair(texel.x), "y": _pair(texel.y), "origin": _pair(texel.origin),
		"z": _absolute_z(sprite), "order": order,
		"shade": [sprite.self_modulate.r, sprite.self_modulate.g, sprite.self_modulate.b],
	})


static func _add_cloth(cloth: ClothStrip, canvas: Transform2D, layout: Dictionary, order: int) -> void:
	var quads: Array = []
	for i in cloth.segments:
		var t0: float = float(i) / cloth.segments
		var t1: float = float(i + 1) / cloth.segments
		var side_a: Vector2 = cloth._side(i) * lerpf(cloth.top_width, cloth.bottom_width, t0) * 0.5
		var side_b: Vector2 = cloth._side(i + 1) * lerpf(cloth.top_width, cloth.bottom_width, t1) * 0.5
		var a: Vector2 = cloth._points[i]
		var b: Vector2 = cloth._points[i + 1]
		quads.append({"points": [_pair(canvas * (a - side_a)), _pair(canvas * (a + side_a)), _pair(canvas * (b + side_b)), _pair(canvas * (b - side_b))], "v": [t0, t1]})
	var path: String = _texture_path(cloth.texture)
	layout["cloths"].append({"part": path.get_file().get_basename(), "texture": path, "size": [cloth.texture.get_width(), cloth.texture.get_height()], "z": _absolute_z(cloth), "order": order, "quads": quads})


static func _texture_path(texture: Texture2D) -> String:
	if texture is CanvasTexture:
		return (texture as CanvasTexture).diffuse_texture.resource_path
	return texture.resource_path


static func _absolute_z(item: CanvasItem) -> int:
	var z: int = item.z_index
	var node: Node = item.get_parent()
	var relative: bool = item.z_as_relative
	while relative and node is CanvasItem:
		z += (node as CanvasItem).z_index
		relative = (node as CanvasItem).z_as_relative
		node = node.get_parent()
	return z


static func _pair(value: Vector2) -> Array:
	return [value.x, value.y]
