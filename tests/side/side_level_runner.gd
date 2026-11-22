extends RefCounted

const LIMIT: int = 21600
const RETRIES: int = 6


static func clear(mode: SideMode, commit: bool = true, boss_difficulty: AiDifficultyData = null) -> Dictionary:
	var attempt: SideSimulation = mode.create_simulation()
	var pilot: SideRoutePilot = SideRoutePilot.new(commit)
	var retries: int = 0
	var total: int = 0
	var intents: Array[Intent] = []
	var controllers: Array[FighterController] = []
	for index in attempt.actor_count:
		intents.append(Intent.new())
	for index in range(1, attempt.actor_count):
		var data: SideEnemyData = attempt.slot_data(index)
		if data.tactic == SideEnemyData.Tactic.BOSS and boss_difficulty != null:
			controllers.append(AiController.new(boss_difficulty, data.character.ai_profile, 31 + index))
		else:
			controllers.append(SideEnemyController.new(data))
	for tick in LIMIT:
		for index in controllers.size():
			var data: SideEnemyData = attempt.occupant(index + 1)
			if data != null and (data.tactic != SideEnemyData.Tactic.BOSS or boss_difficulty != null) and attempt.combatant_active(index + 1):
				controllers[index].produce(attempt, index + 1, intents[index + 1])
			else:
				intents[index + 1].clear()
		pilot.plan(attempt, intents[0])
		attempt.advance(intents)
		total += 1
		mode.remember_checkpoint(attempt)
		if attempt.completed and not attempt.won and not attempt.objective_failed and retries < RETRIES:
			retries += 1
			attempt = mode.create_simulation(mode.get("_checkpoint_state"))
			continue
		if attempt.completed:
			break
	return {"won": attempt.won, "ticks": total, "retries": retries, "sim": attempt}
