class_name EndlessOpsCatalog
extends Resource

@export var steps: int = 7
@export var columns: int = 3
@export var modifier_count: int = 2
@export var offer_count: int = 3
@export var damage_scale: float = 0.6
@export var blade_damage_scale: float = 1.8
@export var secret_chance: float = 0.35
@export var tutorial_damage_scale: float = 0.35
@export var tutorial_hold_seconds: float = 60.0
@export var stage_prep_seconds: float = 1.0
@export var extraction_radius: float = 72.0
@export var event_heal: float = 20.0
@export var event_barriers: int = 2
@export var wave_gap_seconds: float = 16.0
@export var heal_effect_scale: float = 0.45
@export var heal_cooldown_scale: float = 1.5
@export var max_allies: int = 2
@export var event_offer_count: int = 2
@export var events: Array[EndlessOpsEvent] = []
@export var bosses: Array[EndlessOpsBoss] = []
@export var shapes: bool = true
@export var seed_limit: int = 2147483647
@export var chunks: Array[EndlessOpsChunk] = []
@export var rooms: Array[EndlessOpsRoom] = []
@export var upgrades: Array[EndlessOpsUpgrade] = []
@export var modifiers: Array[EndlessOpsModifier] = []
@export var rewards: Array[EndlessOpsReward] = []
@export var tutorial_rooms: PackedInt32Array
@export var tutorial_chunks: PackedInt32Array
@export var tutorial_actions: Array[BlasterOpsStageData] = []
@export var tutorial_hold_room: EndlessOpsRoom
@export var tutorial_hold_waves: int = 2
@export var tutorial_hold_gap_seconds: float = 20.0
