class_name MusicMixData
extends Resource

@export_range(-24.0, 0.0) var combat_db: float = -8.5
@export_range(0.0, 12.0) var impact_dip_db: float = 5.0
@export_range(0.0, 0.2) var impact_attack_seconds: float = 0.02
@export_range(0.0, 1.0) var impact_hold_seconds: float = 0.12
@export_range(0.05, 2.0) var impact_release_seconds: float = 0.35
@export_range(0.1, 5.0) var level_glide_seconds: float = 0.8
@export var side_cue_floors: PackedFloat32Array = [0.0, 0.625, 0.9, 1.0]
@export var boss_sting: MusicData
@export_range(0.0, 1.0) var result_intensity: float = 0.65
