class_name BlasterOpsMissionController
extends BlasterOpsEnemyController

var _charge_direction: Vector2 = Vector2.ZERO
var _charge_phase: int = -1


func produce_all(sim: InfiltrationSimulation) -> Array[InfiltrationIntent]:
	var commands: Array[InfiltrationIntent] = super.produce_all(sim)
	var progress: BlasterOpsMissionState = sim.mission as BlasterOpsMissionState
	if progress == null or progress.definition.phase_target < 0:
		return commands
	var index: int = progress.definition.phase_target
	var actor: InfiltrationActor = sim.targets[index]
	var phase: BlasterOpsPhaseData = progress.definition.phases[progress.phase_index]
	if actor.health <= 0.0 or not actor.spawned:
		return commands
	var offset: Vector2 = sim.player.position - actor.position
	var distance: float = offset.length()
	var side: Vector2 = commands[index].aim.normalized().orthogonal() * phase.strafe
	match phase.movement:
		BlasterOpsPhaseData.Movement.STRAFE:
			if actor.visible_player and distance <= phase.enemy.preferred_range:
				commands[index].movement = side
		BlasterOpsPhaseData.Movement.CHARGE:
			commands[index].movement = _charge(sim, progress, offset, side, phase)
		BlasterOpsPhaseData.Movement.KITE:
			if distance < phase.keep_range:
				commands[index].movement = _navigation.direction(actor.position, actor.position - offset.normalized() * phase.keep_range, actor.radius) * phase.pace
			elif actor.visible_player:
				commands[index].movement = side
		BlasterOpsPhaseData.Movement.LUNGE:
			if distance > phase.close_range:
				commands[index].movement = _navigation.direction(actor.position, sim.player.position, actor.radius) * phase.pace
			elif actor.visible_player:
				commands[index].movement = side
	return commands


func _charge(sim: InfiltrationSimulation, progress: BlasterOpsMissionState, offset: Vector2, side: Vector2, phase: BlasterOpsPhaseData) -> Vector2:
	var cycle: int = maxi(Ticks.from_seconds(phase.charge_interval), 1)
	var telegraph: int = Ticks.from_seconds(phase.charge_telegraph)
	var rush: int = Ticks.from_seconds(phase.charge_seconds)
	var moment: int = sim.tick % cycle
	var start: int = cycle - telegraph - rush
	if _charge_phase != progress.phase_index:
		_charge_phase = progress.phase_index
		_charge_direction = Vector2.ZERO
	if moment < start:
		_charge_direction = Vector2.ZERO
		return side * phase.pace
	if moment < start + telegraph:
		_charge_direction = offset.normalized()
		return Vector2.ZERO
	return _charge_direction
