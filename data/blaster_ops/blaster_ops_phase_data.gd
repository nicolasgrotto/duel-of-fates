class_name BlasterOpsPhaseData
extends Resource

enum Movement { STRAFE, CHARGE, KITE, LUNGE }

@export var health_ratio: float = 1.0
@export var title_key: String
@export var enemy: BlasterOpsEnemyData
@export var strafe: float = 0.0
@export var movement: Movement = Movement.STRAFE
@export var pace: float = 1.0
@export var charge_interval: float = 0.0
@export var charge_telegraph: float = 0.0
@export var charge_seconds: float = 0.0
@export var keep_range: float = 0.0
@export var close_range: float = 0.0
@export var summons: Array[BlasterOpsEnemyData] = []
@export var summon_wave: int = -1
