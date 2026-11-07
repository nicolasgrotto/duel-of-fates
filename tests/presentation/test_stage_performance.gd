extends TestCase

const STEP: int = PixelStage.CAPACITY_STEP


func test_stage_capacity_only_grows_in_steps() -> void:
	var first: Vector2i = PixelStage._capacity_for(Vector2i(500, 280), Vector2i(480, 270))
	assert_eq(first, Vector2i(512, 320))
	assert_eq(first.x % STEP, 0)
	assert_eq(first.y % STEP, 0)
	assert_eq(PixelStage._capacity_for(Vector2i(513, 200), first), Vector2i(576, 320), "a smaller height keeps the capacity")


func test_static_scenery_collects_one_batch() -> void:
	var layer: SceneryLayer = SceneryLayer.new()
	layer._batching = true
	layer._rect(Rect2(0.0, 0.0, 4.0, 2.0), Color.RED)
	layer._line(Vector2.ZERO, Vector2(8.0, 0.0), Color.BLUE, 2.0)
	layer._polygon(PackedVector2Array([Vector2.ZERO, Vector2(4.0, 0.0), Vector2(4.0, 4.0), Vector2(0.0, 4.0)]), Color.GREEN)
	assert_eq(layer._vertices.size(), 18, "two triangles each")
	assert_eq(layer._colors.size(), layer._vertices.size())
	assert_eq(layer._colors[0], Color.RED)
	assert_eq(layer._colors[6], Color.BLUE)
	assert_eq(layer._colors[12], Color.GREEN)
	assert_eq(absf(layer._vertices[6].y), 1.0, "the line keeps its width")
	layer.free()


func test_only_animated_layers_draw_immediately() -> void:
	var layer: SceneryLayer = SceneryLayer.new()
	layer.kind = SceneryLayer.Kind.CRYSTALS
	var animated: SceneryLayer = SceneryLayer.new()
	animated.kind = SceneryLayer.Kind.LAVA
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	root.add_child(layer)
	root.add_child(animated)
	assert_false(layer.is_processing(), "static layers build their mesh once")
	assert_true(animated.is_processing(), "animated layers keep drawing each frame")
	layer.free()
	animated.free()
