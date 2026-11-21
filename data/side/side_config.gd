class_name SideConfig
extends Resource

@export var soft_lock_radius: float = 220.0
@export var pit_damage: float = 18.0
@export var respawn_immunity_seconds: float = 0.8
@export var checkpoint_radius: float = 40.0
@export var loot_radius: float = 24.0
@export var actor_capacity: int = 12
@export var event_capacity: int = 128
@export var projectile_capacity: int = 48
@export var camera_look_ahead: float = 100.0
@export var camera_lift: float = 178.0
@export var camera_response: float = 7.0
@export var camera_air_follow: float = 0.38
@export var reflect_pose_seconds: float = 0.18
@export var max_active_enemies: int = 5
@export var terrain_cell_width: float = 256.0
@export var grenade_power: PowerData = preload("res://data/side/grenade_power.tres")
@export var grenade_lead_seconds: float = 0.35
