class_name EffectsConfig
extends Resource

@export_group("Recipes")
@export var hit_light: EffectRecipe
@export var hit_heavy: EffectRecipe
@export var block: EffectRecipe
@export var block_heavy: EffectRecipe
@export var guard_break: EffectRecipe
@export var clash: EffectRecipe
@export var parry: EffectRecipe
@export var perfect_parry: EffectRecipe
@export var shove: EffectRecipe
@export var blade_lock_start: EffectRecipe
@export var blade_lock_press: EffectRecipe
@export var blade_lock_end: EffectRecipe
@export var knockout: EffectRecipe
@export var evade: EffectRecipe
@export var power_hit: EffectRecipe
@export var power_blocked: EffectRecipe
@export var hazard: EffectRecipe
@export var technique_clash: EffectRecipe
@export var plunge_impact: EffectRecipe
@export var blade_press_start: EffectRecipe
@export var blade_press_end: EffectRecipe
@export var disengage: EffectRecipe
@export var bolt_hit: EffectRecipe
@export var bolt_blocked: EffectRecipe
@export var bolt_reflected: EffectRecipe
@export var bolt_perfect_reflected: EffectRecipe

@export_group("Sparks")
@export var spark_life: float = 0.32
@export var spark_gravity: float = 1400.0
@export var spark_drag: float = 2.5
@export var spark_length: float = 0.022
@export var ring_duration: float = 0.25
@export var blade_contact_snap: float = 40.0
@export var spark_width: float = 2.4
@export var spark_force_light: float = 0.8
@export var spark_force_heavy: float = 1.3
@export var spark_force_technique: float = 1.6

@export_group("Framing")
@export var neutral_grid_height: int = 360
@export_enum("Continuous", "Integer steps", "Step transition") var zoom_mode: int = 0
@export var zoom_step_transition: float = 0.18
@export var ground_screen_ratio: float = 0.8
@export var framing_margin: float = 330.0
@export var arena_margin: float = 160.0
@export var follow_speed: float = 6.0
@export var zoom_speed: float = 3.0
@export var jump_follow: float = 0.35

@export_group("Camera")
@export var punch_in_return: float = 0.25
@export var flash_decay: float = 0.18
@export var hit_flash_duration: float = 0.06
@export var reduced_motion_scale: float = 0.25
@export var reduced_spark_scale: float = 0.5

@export_group("Pose follow")
@export var attack_follow: float = 60.0
@export var pose_follow: float = 16.0
@export var attacker_recoil: float = 3.0
@export var attacker_recoil_time: float = 0.12

@export_group("Blade")
@export var ignition: float = 0.3
@export var extinguish: float = 0.45
@export var trail_duration: float = 0.15
@export var parry_flare: float = 0.15

@export_group("Blade layers")
@export var blade_core_width: float = 3.0
@export var blade_color_width: float = 6.0
@export var blade_halo_inner_width: float = 10.0
@export var blade_halo_outer_width: float = 14.0
@export var blade_halo_wide_width: float = 22.0
@export_range(0.0, 1.0) var blade_color_alpha: float = 0.95
@export_range(0.0, 1.0) var blade_halo_inner_alpha: float = 0.42
@export_range(0.0, 1.0) var blade_halo_outer_alpha: float = 0.2
@export_range(0.0, 1.0) var blade_halo_wide_alpha: float = 0.08
@export var blade_flicker_amount: float = 0.1
@export var blade_flicker_speed: float = 23.0
@export var blade_light_flicker: float = 0.05
@export_range(0.0, 1.0) var reduced_glow_scale: float = 0.6

@export_group("Blade trail")
@export_range(0.0, 1.0) var trail_new_alpha: float = 0.62
@export_range(0.0, 1.0) var trail_mid_alpha: float = 0.36
@export_range(0.0, 1.0) var trail_old_alpha: float = 0.16
@export_range(0.0, 1.0) var trail_new_base: float = 0.3
@export_range(0.0, 1.0) var trail_mid_base: float = 0.42
@export_range(0.0, 1.0) var trail_old_base: float = 0.55
@export_range(0.0, 1.0) var trail_edge_alpha: float = 0.8
@export_range(0.0, 1.0) var trail_edge_white: float = 0.6

@export_group("Blade light")
@export var blade_light_energy: float = 1.1
@export var blade_light_scale: float = 2.8
@export var blade_light_height: float = 40.0
@export var blade_light_flare: float = 4.0
@export_range(0.0, 1.0) var blade_second_light_share: float = 0.7
@export var blade_light_limit: int = 4
@export var web_blade_light_limit: int = 4

@export_group("Evade")
@export var evade_glow_duration: float = 0.3
@export var evade_glow_radius: float = 22.0
@export_range(0.0, 1.0) var evade_glow_alpha: float = 0.55
@export var evade_glow_bloom: float = 0.35

@export_group("Fighter intros")
@export var hood_lower_time: float = 0.4
@export var hood_lower_offset: Vector2 = Vector2(-6.0, 18.0)
@export var cloak_fling: Vector2 = Vector2(100.0, -90.0)
@export var cloak_fade_time: float = 0.8

@export_group("Finishers")
@export var finisher_hold: float = 0.35
@export var finisher_slide_time: float = 0.45
@export var finisher_slide_distance: float = 18.0
@export var finisher_topple_speed: float = 2.6
@export var finisher_drop_gravity: float = 900.0
@export var finisher_lower_delay: float = 0.6
@export var finisher_fling_speed: Vector2 = Vector2(380.0, -260.0)
@export var finisher_fling_gravity: float = 1400.0
@export var finisher_fling_spin: float = 7.0
@export var finisher_fling_skid: float = 0.18
@export var finisher_edge_cooling: float = 1.6
@export var finisher_edge_width: float = 3.0
@export var finisher_smoke_interval: float = 0.18
@export var finisher_streak_time: float = 0.3
@export var finisher_streak_width: float = 6.0
@export var finisher_streak_height: float = 82.0
@export var finisher_cutter_pose: float = 1.1
@export var xray_time: float = 0.6
@export var xray_flicker: float = 14.0
@export var char_time: float = 0.3
@export var blast_time: float = 0.75
@export var blast_distance: float = 300.0
@export var blast_arc: float = 110.0
@export var blast_embers: int = 26
@export var neck_embers: int = 14
@export var ember_speed: float = 260.0
@export var ember_life: float = 0.8
@export var stab_hole_radius: float = 5.0

@export_group("Letterbox")
@export var letterbox_height: float = 0.11
@export var letterbox_speed: float = 4.0
@export var perfect_parry_letterbox: float = 0.35

@export_group("Signature")
@export var desaturation: float = 0.15

@export_group("Flow")
@export var mass_letterbox: float = 1.6
@export var mass_pull_back: float = 0.18
@export var pull_back_speed: float = 2.5

@export_group("Pixel grid")
@export var units_per_pixel: float = 1.5
@export var fade_steps: int = 3
@export var heavy_glint: float = 0.2
@export var lock_spark_interval: float = 0.07
@export var lock_pulse_interval: float = 0.45
@export var lock_pulse_radius: float = 30.0

@export_group("Web")
@export var web_glow: bool = true
@export var web_light_scale: float = 2.8
@export var replay_ticks_per_frame: int = 240

@export_group("Mobile")
@export var mobile_glow: bool = false
@export var mobile_blade_light_limit: int = 2

@export_group("Bolts")
@export var bolt_guard_lead: float = 0.35
@export var bolt_guard_segment: float = 60.0
@export var emitter_flash: float = 0.25
@export var finisher_shot_time: float = 0.12
@export var finisher_shot_width: float = 5.0
@export var face_light_steps: int = 0
@export var face_light_ceiling: float = 0.0
