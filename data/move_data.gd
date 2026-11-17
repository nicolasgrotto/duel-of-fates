class_name MoveData
extends Resource

const DEFAULT_PROJECTILE_TIER_SCALES: PackedFloat32Array = [1.0]

enum Kind { LIGHT, HEAVY, FORWARD_HEAVY, COUNTER, SHOVE, AERIAL_LIGHT, AERIAL_HEAVY, LOCK_FINISH, ABILITY, STANCE, TECHNIQUE, DISENGAGE }
enum Limb { NONE, ARM, LEG, HEAD }
enum Cut { ARC, DESCENDING, RISING, HORIZONTAL, THRUST, SPIN, SCISSOR }
enum BladeHand { MAIN, OFF, BOTH, CROSS, FOLLOW }
enum TechniqueStyle { ARC, DASH, THROW, THRUST, RISING, FLURRY, LUNGE, PLUNGE, WAVE, SHOT }

@export var id: StringName
@export var icon: Texture2D
@export var kind: Kind = Kind.LIGHT

@export_group("Timing")
@export var startup: float = 0.1
@export var active: float = 0.1
@export var recovery: float = 0.2

@export_group("Effect")
@export var damage: float = 10.0
@export var vigor_cost: float = 8.0
@export var block_vigor_cost: float = 8.0
@export var knockback: float = 40.0
@export var block_push: float = 30.0
@export var hitstun: float = 0.35
@export var blockstun: float = 0.24
@export var lunge: float = 20.0

@export_group("Hitbox")
@export var reach: float = 100.0
@export var hitbox_bottom: float = 40.0
@export var hitbox_top: float = 140.0
@export var blade_reach: float = 60.0

@export_group("Properties")
@export var counts_as_heavy: bool = false
@export var armor_hits: int = 0
@export_range(0.0, 1.0) var armor_damage_ratio: float = 1.0
@export var armor_in_active: bool = false
@export var hits_behind: bool = false
@export var dive_speed: float = 0.0
@export var aerial_technique: bool = false

@export_group("Technique")
@export var multi_hits: int = 1
@export var multi_interval: float = 0.07
@export var airborne_bonus: float = 0.0
@export var launch_speed: float = 0.0
@export var throws_blade: bool = false
@export var projectile_speed: float = 0.0
@export var projectile_range: float = 0.0
@export var projectile_size: float = 0.0
@export var projectile_tier_scales: PackedFloat32Array = DEFAULT_PROJECTILE_TIER_SCALES
@export var routes: Array[ChainRoute] = []
@export var from_guard: bool = false
@export var required_sidearm: WeaponData.Sidearm = WeaponData.Sidearm.NONE
@export var bolt: BoltData
@export var draws_sidearm: bool = false
@export var shot_count: int = 1
@export var shot_interval: float = 0.12
@export var burst_cancellable: bool = false
@export var recovery_on_hit: float = -1.0
@export var dash_in_startup: bool = false

@export_group("Consequences")
@export var can_blade_lock: bool = false
@export var wound_limb: Limb = Limb.NONE
@export var finisher_limb: Limb = Limb.ARM
@export var cinematic_finisher: Finisher.Kind = Finisher.Kind.NONE

@export_group("Presentation")
@export var blade_angle_windup: float = -120.0
@export var blade_angle_strike: float = 30.0
@export var technique_style: TechniqueStyle = TechniqueStyle.ARC
@export var cut: Cut = Cut.ARC
@export var blade_hand: BladeHand = BladeHand.MAIN
@export var pose_track: PoseTrack


func projectile_scale(tier: int) -> float:
	if projectile_tier_scales.is_empty():
		return 1.0
	return projectile_tier_scales[clampi(tier, 0, projectile_tier_scales.size() - 1)]


func usable_by(character: CharacterData) -> bool:
	return required_sidearm == WeaponData.Sidearm.NONE or character.weapon.sidearm == required_sidearm


func startup_ticks() -> int:
	return Ticks.from_seconds(startup)


func active_ticks() -> int:
	return maxi(Ticks.from_seconds(active), 1) if active > 0.0 else 0


func recovery_ticks() -> int:
	return Ticks.from_seconds(recovery)


func total_ticks() -> int:
	return startup_ticks() + active_ticks() + recovery_ticks()


func is_heavy() -> bool:
	return kind == Kind.HEAVY or kind == Kind.FORWARD_HEAVY or kind == Kind.AERIAL_HEAVY or counts_as_heavy


func is_aerial() -> bool:
	return kind == Kind.AERIAL_LIGHT or kind == Kind.AERIAL_HEAVY or aerial_technique


func is_technique() -> bool:
	return kind == Kind.TECHNIQUE


func is_blade() -> bool:
	return kind != Kind.SHOVE and kind != Kind.LOCK_FINISH and kind != Kind.STANCE


func can_clash() -> bool:
	return is_blade() and not throws_blade and technique_style != TechniqueStyle.WAVE and technique_style != TechniqueStyle.SHOT


func chained(trigger: ChainRoute.Trigger) -> MoveData:
	for route in routes:
		if route.trigger == trigger and route.move != null:
			return route.move
	return null


func follow_up() -> MoveData:
	var pressed: MoveData = chained(ChainRoute.Trigger.SPECIAL)
	return pressed if pressed != null else chained(ChainRoute.Trigger.AUTO)
