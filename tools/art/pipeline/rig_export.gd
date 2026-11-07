extends Node

const SETTLE_FRAMES: int = 30

var _order: int = 0


func _ready() -> void:
	SaveService.path = "user://capture_progress.cfg"
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("usage: -- <fighter id> <output folder> [art resource path]")
		get_tree().quit(2)
		return
	var data: CharacterData = load(CharacterRoster.path(StringName(args[0]))) as CharacterData
	if args.size() > 2:
		data = data.duplicate()
		data.art = load(args[2]) as FighterArt
	var preview: FighterPreview = FighterPreview.new()
	add_child(preview)
	preview.show_fighter(data, data.costumes[0], data.blade_colors[0])
	preview._viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_export.call_deferred(preview, args[0], args[1])


func _export(preview: FighterPreview, id: String, folder: String) -> void:
	for frame in SETTLE_FRAMES:
		await get_tree().process_frame
	preview.set_process(false)
	preview._blade.visible = false
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image: Image = preview._viewport.get_texture().get_image()
	image.save_png(folder.path_join("%s_rig.png" % id))
	var canvas: Transform2D = preview._viewport.get_canvas_transform()
	var layout: Dictionary = {"size": [image.get_width(), image.get_height()], "sprites": [], "cloths": [], "hilt": {}}
	_order = 0
	_collect(preview._rig, canvas, layout, 0)
	var hilt: HiltView = preview._rig._hilt
	var hilt_transform: Transform2D = canvas * hilt.get_global_transform()
	layout["hilt"] = {"from": _pair(hilt_transform * hilt.geometry.hilt_from), "to": _pair(hilt_transform * hilt.geometry.hilt_to), "z": _absolute_z(hilt)}
	var file: FileAccess = FileAccess.open(folder.path_join("%s_layout.json" % id), FileAccess.WRITE)
	file.store_string(JSON.stringify(layout, " "))
	file.close()
	print("rig layout saved %s" % folder)
	get_tree().quit()


func _collect(node: Node, canvas: Transform2D, layout: Dictionary, depth: int) -> void:
	for child in node.get_children():
		_order += 1
		if child is Sprite2D and (child as Sprite2D).is_visible_in_tree():
			_add_sprite(child as Sprite2D, canvas, layout)
		elif child is ClothStrip and (child as ClothStrip).is_visible_in_tree():
			_add_cloth(child as ClothStrip, canvas, layout)
		_collect(child, canvas, layout, depth + 1)


func _add_sprite(sprite: Sprite2D, canvas: Transform2D, layout: Dictionary) -> void:
	var texel: Transform2D = canvas * sprite.get_global_transform() * Transform2D(0.0, sprite.offset)
	var path: String = _texture_path(sprite.texture)
	layout["sprites"].append({
		"bone": String(sprite.get_parent().name),
		"part": path.get_file().get_basename(),
		"texture": path,
		"size": [sprite.texture.get_width(), sprite.texture.get_height()],
		"x": _pair(texel.x), "y": _pair(texel.y), "origin": _pair(texel.origin),
		"z": _absolute_z(sprite), "order": _order,
		"shade": [sprite.self_modulate.r, sprite.self_modulate.g, sprite.self_modulate.b],
	})


func _add_cloth(cloth: ClothStrip, canvas: Transform2D, layout: Dictionary) -> void:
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
	layout["cloths"].append({"part": path.get_file().get_basename(), "texture": path, "size": [cloth.texture.get_width(), cloth.texture.get_height()], "z": _absolute_z(cloth), "order": _order, "quads": quads})


func _texture_path(texture: Texture2D) -> String:
	if texture is CanvasTexture:
		return (texture as CanvasTexture).diffuse_texture.resource_path
	return texture.resource_path


func _absolute_z(item: CanvasItem) -> int:
	var z: int = item.z_index
	var node: Node = item.get_parent()
	var relative: bool = item.z_as_relative
	while relative and node is CanvasItem:
		z += (node as CanvasItem).z_index
		relative = (node as CanvasItem).z_as_relative
		node = node.get_parent()
	return z


func _pair(value: Vector2) -> Array:
	return [value.x, value.y]
