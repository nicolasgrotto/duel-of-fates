class_name SideLevelData
extends Resource

const SideSectionData = preload("res://data/side/side_section_data.gd")
const SideDeviceData = preload("res://data/side/side_device_data.gd")

@export var id: StringName
@export var title_key: StringName
@export var briefing_key: StringName
@export var arena: ArenaData
@export var start_position: Vector2
@export var start_facing: int = 1
@export var world_bounds: Rect2
@export var platforms: Array[Rect2] = []
@export var one_way_platforms: Array[Rect2] = []
@export var checkpoints: PackedVector2Array
@export var enemies: Array[SideEnemyData] = []
@export var exit_area: Rect2
@export var needs_clear: bool = true
@export var tutorial: bool = false
@export var surface_index: int = -1
@export var boss_section: Rect2
@export var boss_difficulty: AiDifficultyData
@export var loot_position: Vector2
@export var loot_color: Color = Color.TRANSPARENT
@export var sections: Array[SideSectionData] = []
@export var devices: Array[SideDeviceData] = []
@export var music: MusicData
