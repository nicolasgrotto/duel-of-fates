extends RefCounted

const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const Layers := preload("res://tools/inspect/capture/layers.gd")
const FOLDER: String = "parts"
const HIDDEN_GROUPS: PackedStringArray = ["frame", "arm", "hand", "hilt", "sidearm", "blaster", "marks"]
const SETTLE_FRAMES: int = 2

var _stage: Stage
var _folder: String
var _relative: String
var _files: Dictionary = {}


func capture(stage: Stage, folder: String, relative: String, pose: String) -> Dictionary:
	_stage = stage
	_folder = folder.path_join(FOLDER).path_join(pose)
	_relative = relative.path_join(FOLDER).path_join(pose)
	DirAccess.make_dir_recursive_absolute(_folder)
	var view: FighterView = stage.subject_view()
	var rig: FighterRig = view.rig
	var viewport: SubViewport = (stage.screen._stage as PixelStage).viewport
	var hidden: Array[Node] = []
	isolate(viewport, rig, hidden)
	view.set_process(false)
	var transparent: bool = viewport.transparent_bg
	viewport.transparent_bg = true
	var items: Array[Dictionary] = Layers.rig_items(rig)
	var result: Dictionary = {"frame_shown": rig.drawn_body_shown(), "rig_scale": absf(rig.scale.y)}
	await _render("whole", SETTLE_FRAMES)
	await _render_rig(rig, items)
	if rig.drawn_body_shown():
		result.merge(_texture_size(rig._drawn))
		result.merge(_texture_mapping(stage, rig))
		await _render_frame(rig, items)
		result["pieces"] = await _render_leftovers(items)
	_restore(items)
	viewport.transparent_bg = transparent
	view.set_process(true)
	for node in hidden:
		node.visible = true
	result["files"] = _files
	return result


static func isolate(node: Node, keep: Node, hidden: Array[Node]) -> void:
	isolate_all(node, [keep], hidden)


static func isolate_all(node: Node, keeps: Array[Node], hidden: Array[Node]) -> void:
	for child in node.get_children():
		if keeps.has(child):
			continue
		if keeps.any(func(keep: Node) -> bool: return child.is_ancestor_of(keep)):
			isolate_all(child, keeps, hidden)
			continue
		if (child is CanvasItem or child is CanvasLayer) and child.visible:
			child.visible = false
			hidden.append(child)


func _render_rig(rig: FighterRig, items: Array[Dictionary]) -> void:
	if rig._drawn == null:
		return
	rig._drawn.visible = false
	for part: CanvasItem in rig._drawn._parts:
		part.visible = not part.has_meta(&"severed")
	await _render("rig")
	for part: CanvasItem in rig._drawn._parts:
		part.visible = false
	_restore(items)


func _render_frame(rig: FighterRig, items: Array[Dictionary]) -> void:
	for item in items:
		item["item"].visible = item["item"] == rig._drawn
	await _render("frame")
	_restore(items)


func _render_leftovers(items: Array[Dictionary]) -> PackedStringArray:
	var remaining: Array[Dictionary] = []
	for item in items:
		var keep: bool = not HIDDEN_GROUPS.has(item["group"]) and not _declared_tip(item["item"])
		item["item"].visible = keep
		if keep:
			remaining.append(item)
	await _render("leftovers")
	var names: PackedStringArray = []
	for item in remaining:
		item["item"].visible = false
		await _render("without/" + String(item["name"]).replace(":", "_"))
		item["item"].visible = true
		names.append(item["name"])
	return names


func _render(name: String, frames: int = 1) -> void:
	for frame in frames:
		await RenderingServer.frame_post_draw
	var file: String = name + ".png"
	DirAccess.make_dir_recursive_absolute(_folder.path_join(file).get_base_dir())
	_stage.native_image().save_png(_folder.path_join(file))
	_files[name] = _relative.path_join(file)


func _restore(items: Array[Dictionary]) -> void:
	for item in items:
		item["item"].visible = true


func _texture_size(drawn: DrawnBody) -> Dictionary:
	var image: Image = (drawn.texture as CanvasTexture).diffuse_texture.get_image()
	var used: Rect2i = image.get_used_rect()
	return {"texture_size": [used.size.x, used.size.y], "drawn_scale": absf(drawn.scale.y)}


func _texture_mapping(stage: Stage, rig: FighterRig) -> Dictionary:
	var drawn: DrawnBody = rig._drawn
	var to_texel: Transform2D = Transform2D(0.0, -drawn.offset) * drawn.get_global_transform().affine_inverse()
	var from_native: Transform2D = to_texel * stage.native_to_global()
	return {
		"texture": drawn.frame_set.frames[drawn.current].texture.resource_path,
		"native_to_texel": [from_native.x.x, from_native.x.y, from_native.y.x, from_native.y.y, from_native.origin.x, from_native.origin.y],
		"offset": [drawn.offset.x, drawn.offset.y],
	}


func _declared_tip(item: CanvasItem) -> bool:
	return item is ClothStrip and (item as ClothStrip).painted_fraction > 0.0
