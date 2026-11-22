class_name SagaData
extends Resource

const TreeNodeData = preload("res://data/story/story_tree_node.gd")

@export var chapters: Array[SagaChapter] = []
@export var opening_credits: int = 0
@export var aurora_tree: Array[TreeNodeData] = []
@export var eclipse_tree: Array[TreeNodeData] = []
@export var milestone_chapters: PackedInt32Array
@export var flag_beats: Dictionary[String, StringName] = {}


func power_tree(path: int) -> Array[TreeNodeData]:
	return aurora_tree if path == 0 else eclipse_tree


func apply_trees(profile: StoryCampaign) -> void:
	if not aurora_tree.is_empty() and not eclipse_tree.is_empty():
		profile.use_power_trees(aurora_tree, eclipse_tree, milestone_chapters)
