class_name SideEnemyData
extends Resource

enum Tactic { BLADE, SHOOTER, SHIELD, TURRET, HEAVY, BOSS }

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
