class_name SagaEmbeds
extends RefCounted


static func prepare(beat: SagaBeat, profile: StoryCampaign, space: SpaceProgress, training: bool = false) -> RefCounted:
	var payload: Resource = beat.tutorial if training else beat.payload
	if payload == null:
		return null
	if payload is LessonData:
		return SagaDuel.new(LessonMode.new(payload as LessonData), null)
	match beat.kind:
		SagaBeat.Kind.INFILTRATION, SagaBeat.Kind.INCURSION:
			return _operations(payload as InfiltrationMissionData, profile, beat.faction_look if not training else null)
		SagaBeat.Kind.SPACE:
			return SpaceMode.new(payload as SpaceMissionData, space.loadout(), true)
		SagaBeat.Kind.SIDE:
			var loadout: SideLoadout = SideLoadout.new()
			loadout.powers = profile.equipped_powers()
			loadout.flow_level = profile.attributes[&"flow"]
			loadout.costume = profile.appearance()
			loadout.blade_color = profile.blade_color()
			return SideMode.new(payload as SideLevelData, profile.protagonist(), loadout, true)
		SagaBeat.Kind.DUEL:
			return SagaDuel.new(StoryMode.new(profile, payload as EncounterData), profile)
		SagaBeat.Kind.HUNT:
			return SagaDuel.new(HuntMode.new(payload as HuntData), profile)
	return null


static func _operations(mission: InfiltrationMissionData, profile: StoryCampaign, faction: InfiltrationFactionLook) -> InfiltrationMode:
	var hero: CharacterData = profile.protagonist()
	var equipment: BlasterOpsLoadout = BlasterOpsTraining.mission_loadout(hero, profile.blaster_data().id if profile.blaster_equipped() else &"")
	if not profile.blaster_equipped():
		equipment.blaster = null
		equipment.integrated = false
		equipment.switchable = false
	if mission is BlasterOpsMissionData and (mission as BlasterOpsMissionData).tutorial:
		var forced: StringName = (mission as BlasterOpsMissionData).forced_weapon
		if forced != &"":
			equipment = BlasterOpsTraining.mission_loadout(hero, forced)
	var look: InfiltrationLook = BlasterOpsTraining.look(hero)
	var mode: InfiltrationMode
	if mission is BlasterOpsMissionData:
		mode = BlasterOpsMode.new(mission as BlasterOpsMissionData, hero, equipment, true, look)
	else:
		mode = InfiltrationMode.new(mission, hero, equipment, look, true)
	mode.faction_look = faction
	mode.configuration = _operations_config(hero)
	return mode


static func _operations_config(hero: CharacterData) -> BlasterOpsConfig:
	var config: BlasterOpsConfig = BlasterOpsTraining.CONFIG.duplicate() as BlasterOpsConfig
	var attributes: CombatConfig = DuelMode.CONFIG
	var baseline: float = attributes.attribute_multiplier(StoryCampaign.CAMPAIGN.start_attribute)
	var vigor_scale: float = attributes.attribute_multiplier(hero.vigor) / baseline
	var speed_scale: float = attributes.attribute_multiplier(hero.agility) / baseline
	config.health *= attributes.attribute_multiplier(hero.health) / baseline
	config.vigor *= vigor_scale
	config.vigor_regeneration *= vigor_scale
	config.swing_damage *= attributes.attribute_multiplier(hero.blade) / baseline
	config.walk_speed *= speed_scale
	config.run_speed *= speed_scale
	config.sneak_speed *= speed_scale
	return config
