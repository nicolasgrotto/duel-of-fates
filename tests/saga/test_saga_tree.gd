extends TestCase

const SAVE_PATH: String = "user://test_saga_tree.cfg"
const CATALOG: PowerCatalog = preload("res://data/powers/catalog.tres")
const SAGA: SagaData = preload("res://data/saga/campaign.tres")


func _saga_profile(path: int) -> StoryCampaign:
	var profile: StoryCampaign = StoryCampaign.create("Iria", path, 0, 0, 1, 1)
	SAGA.apply_trees(profile)
	return profile


func _ids(tree: Array) -> Array[StringName]:
	var ids: Array[StringName] = []
	for node in tree:
		ids.append(node.node_id())
	return ids


func _cost(tree: Array) -> int:
	var total: int = 0
	for node in tree:
		total += node.cost
	return total


func test_saga_trees_are_the_neutral_powers_plus_the_chosen_side() -> void:
	var sides: Array[PowerData.Path] = [PowerData.Path.AURORA, PowerData.Path.ECLIPSE]
	for path in 2:
		var expected: Array[StringName] = []
		for power in CATALOG.powers:
			if power.path == PowerData.Path.COMMON or power.path == sides[path]:
				expected.append(power.id)
		var ids: Array[StringName] = _ids(SAGA.power_tree(path))
		ids.sort()
		expected.sort()
		assert_eq(ids, expected, "path %d" % path)
	assert_eq(SAGA.aurora_tree.size(), 13)
	assert_eq(SAGA.eclipse_tree.size(), 14)
	assert_eq(_cost(SAGA.aurora_tree), 29)
	assert_eq(_cost(SAGA.eclipse_tree), 32)


func test_story_trees_keep_twelve_nodes_and_their_costs() -> void:
	assert_eq(StoryCampaign.CAMPAIGN.aurora_tree.size(), 12)
	assert_eq(StoryCampaign.CAMPAIGN.eclipse_tree.size(), 12)
	assert_eq(_cost(StoryCampaign.CAMPAIGN.aurora_tree), 26)
	assert_eq(_cost(StoryCampaign.CAMPAIGN.eclipse_tree), 27)
	var story: StoryCampaign = StoryCampaign.create("Kael", 0, 0, 0, 0, 1)
	assert_eq(story.power_tree(), StoryCampaign.CAMPAIGN.aurora_tree)
	assert_true(story.milestone_chapters.is_empty())


func test_new_nodes_follow_parent_balance_and_tier() -> void:
	var eclipse: StoryCampaign = _saga_profile(1)
	var tree: Array = eclipse.power_tree()
	var throw: Variant = tree[3]
	assert_eq(throw.power.id, &"throw")
	eclipse.skill_points = 20
	assert_false(eclipse.buy(throw), "needs Drain first")
	assert_true(eclipse.buy(tree[1]))
	assert_true(eclipse.buy(tree[2]))
	assert_true(eclipse.buy(throw))
	assert_true(eclipse.learned.has(&"throw"))
	var aurora: StoryCampaign = _saga_profile(0)
	aurora.skill_points = 40
	var line: Array = aurora.power_tree()
	for index in range(1, 11):
		assert_true(aurora.buy(line[index]), "node %d" % index)
	assert_eq(line[10].power.id, &"fracture")
	assert_true(aurora.learned.has(&"fracture"))
	var states: StoryPowerTree = StoryPowerTree.new(aurora)
	assert_eq(states.nodes[10].state, StoryPowerTree.State.TIER_BLOCKED)
	aurora.attributes[&"flow"] = 4
	states.rebuild()
	assert_eq(states.nodes[10].state, StoryPowerTree.State.LEARNED)
	var poor: StoryCampaign = _saga_profile(0)
	assert_false(poor.buy(poor.power_tree()[1]), "no points")


func test_saga_milestones_are_chapters_three_and_six() -> void:
	var states: StoryPowerTree = StoryPowerTree.new(_saga_profile(0))
	assert_eq(states.milestone_chapters, PackedInt32Array([3, 6]))


func test_layout_keeps_the_story_grid_and_places_every_saga_node_once() -> void:
	var story: Dictionary = StoryPowerTree.layout(StoryCampaign.CAMPAIGN.aurora_tree)
	assert_eq(story["columns"], 4)
	assert_eq(story["rows"], 3)
	for index in 12:
		var column: int = index if index < 4 else (7 - index if index < 8 else index - 8)
		var row: int = 0 if index < 4 else (1 if index < 8 else 2)
		assert_eq(story["cells"][index], Vector2i(column, row), "story node %d" % index)
	var blade: Dictionary = StoryPowerTree.layout(StoryCampaign.CAMPAIGN.blade_tree)
	assert_eq(blade["cells"][4], Vector2i(3, 1))
	for path in 2:
		var saga: Dictionary = StoryPowerTree.layout(SAGA.power_tree(path))
		var seen: Dictionary = {}
		for cell in saga["cells"]:
			assert_false(seen.has(cell), "path %d cell %s" % [path, cell])
			seen[cell] = true
			assert_lt(float(cell.x), float(saga["columns"]))
			assert_lt(float(cell.y), float(saga["rows"]))
		assert_eq(saga["columns"], 5)


func test_saga_profile_reloads_with_the_saga_trees() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	var progress: SagaProgress = SagaProgress.new(SagaMode.campaign_data(), SAVE_PATH)
	assert_eq(progress.open_profile(StoryCampaign.create("Iria", 1, 0, 0, 1, 1)), OK)
	assert_eq(progress.profile.power_tree().size(), 14)
	var loaded: SagaProgress = SagaProgress.new(SagaMode.campaign_data(), SAVE_PATH)
	loaded.read()
	assert_eq(loaded.profile.power_tree().size(), 14)
	assert_eq(loaded.profile.milestone_chapters, PackedInt32Array([3, 6]))
	DirAccess.remove_absolute(SAVE_PATH)
