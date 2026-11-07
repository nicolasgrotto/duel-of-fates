extends Node

const SETTLE_FRAMES: int = 30


func _ready() -> void:
	SaveService.path = "user://capture_progress.cfg"
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("usage: -- <fighter id> <output folder>")
		get_tree().quit(2)
		return
	var data: CharacterData = load(CharacterRoster.path(StringName(args[0]))) as CharacterData
	var preview: FighterPreview = FighterPreview.new()
	add_child(preview)
	preview.show_fighter(data, data.costumes[0], data.blade_colors[0])
	preview._viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_export.call_deferred(preview, args[0], args[1])


func _export(preview: FighterPreview, id: String, folder: String) -> void:
	for frame in SETTLE_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = preview._viewport.get_texture().get_image()
	var path: String = folder.path_join("%s_idle.png" % id)
	image.save_png(path)
	print("reference saved %s %s" % [path, image.get_size()])
	get_tree().quit()
