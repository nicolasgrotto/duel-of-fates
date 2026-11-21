class_name SideEnemyData
extends Resource

enum Tactic { BLADE, SHOOTER, SHIELD, TURRET, HEAVY, BOSS, SNIPER, GRENADIER, ACROBAT, ADEPT }

@export var character: CharacterData
@export var tactic: Tactic
@export var spawn: Vector2
@export var facing: int = -1
@export var outfit_index: int = 0
@export var armored: bool = false
@export var health_ratio: float = 0.3
@export var attack_range: float = 100.0
@export var sight_range: float = 420.0
@export var vertical_range: float = 90.0
@export var attack_interval: float = 1.5
@export var section: int = 0
@export var wave: int = 0
@export var patrol_range: float = 0.0
@export var retreat_range: float = 0.0
@export var aim_seconds: float = 1.2
@export var lock_seconds: float = 0.3
@export var grenade_delay: float = 0.9
@export var grenade_radius: float = 40.0
@export var grenade_damage: float = 12.0
@export var jump_cooldown: float = 1.6
@export var jump_points: PackedVector2Array
@export var powers: Array[PowerData] = []
