class_name SidePowerView
extends PowerView


func attach(side: SideSimulation) -> void:
	sim = side


func _on_power_active(event: CombatEvent) -> void:
	if event.power.kind != PowerData.Kind.FREEZE:
		super._on_power_active(event)
		return
	var caster: FighterState = sim.fighters[event.source]
	var target: FighterState = (sim as SideSimulation).target_of(caster)
	if target == null:
		return
	var hand: Vector2 = views[caster.index].hand_position(false)
	var reach: float = absf(views[target.index].body_center().x - hand.x)
	_burst(Burst.FREEZE_RIPPLE, hand, caster.facing, vfx.freeze_ripple_time, reach, tier_color(caster.flow_tier))
