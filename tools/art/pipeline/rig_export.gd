extends Node

const SETTLE_FRAMES: int = 30
const RIG_LAYOUT: GDScript = preload("res://tools/art/pipeline/rig_layout.gd")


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
	var layout: Dictionary = RIG_LAYOUT.collect(preview._rig, canvas)
	layout["size"] = [image.get_width(), image.get_height()]
	var file: FileAccess = FileAccess.open(folder.path_join("%s_layout.json" % id), FileAccess.WRITE)
	file.store_string(JSON.stringify(layout, " "))
	file.close()
	print("rig layout saved %s" % folder)
	get_tree().quit()

