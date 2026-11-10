extends RefCounted

const Stage := preload("res://tools/inspect/capture/inspect_stage.gd")
const Leftovers := preload("res://tools/inspect/capture/leftovers.gd")
const POSE: String = "guard"
const SETTLE_FRAMES: int = 2


func capture(stage: Stage, folder: String, relative: String) -> Dictionary:
	var view: FighterView = stage.subject_view()
	var blade: BladeView = view.blade
	var viewport: SubViewport = (stage.screen._stage as PixelStage).viewport
	var hidden: Array[Node] = []
	Leftovers.isolate(viewport, blade, hidden)
	view.set_process(false)
	for frame in SETTLE_FRAMES:
		await RenderingServer.frame_post_draw
	var file: String = "blade_" + POSE + ".png"
	var image: Image = stage.native_image()
	image.save_png(folder.path_join(file))
	var clear: Color = image.get_pixel(0, 0)
	var screen_file: String = "blade_" + POSE + "_screen.png"
	stage.screen_image().save_png(folder.path_join(screen_file))
	var to_screen: Transform2D = stage.native_to_screen()
	var segments: Array = []
	for index in blade._blade_count:
		var points: PackedVector2Array = blade._blades[index]
		segments.append([stage.native_point(blade.to_global(points[0])), stage.native_point(blade.to_global(points[1]))])
	view.set_process(true)
	for node in hidden:
		node.visible = true
	return {
		"file": relative.path_join(file),
		"screen_file": relative.path_join(screen_file),
		"native_to_screen": [to_screen.x.x, to_screen.y.y, to_screen.origin.x, to_screen.origin.y],
		"segments": segments,
		"width_scale": blade.width_scale,
		"glow": stage.screen._screen_glow != null,
		"clear": [clear.r8, clear.g8, clear.b8],
	}
