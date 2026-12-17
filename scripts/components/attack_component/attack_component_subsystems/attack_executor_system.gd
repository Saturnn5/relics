class_name AttackExecutorSystem extends Node

@onready var attack_component: AttackComponent = $".."
@onready var movement_component: MovementComponent = $"../../MovementComponent"

func execute_move(
		move: AttackMove,
		context: AttackContextData
) -> void:
	for action in move.actions:
		await execute_action(action, context)

func execute_action(
		action: AttackAction,
		context: AttackContextData
) -> void:
	# lock movement
	var locked_movement: bool = (action.dash != null and action.dash.lock_movement)
	if locked_movement:
			movement_component.disable_movement()

	# foreswing dash check
	try_dash(action, context, AttackDashData.DashPhase.FORESWING)

	# foreswing
	await get_tree().create_timer(action.timing.foreswing).timeout

	# create hitbox
	attack_component.spawner.spawn_hitbox(action, context)

	for spawn_data in action.spawned_attacks:
		if spawn_data.trigger == AttackSpawnData.SpawnTrigger.IMMEDIATE:
			attack_component.spawner.spawn_child_attack(
					spawn_data,
					context
			)

	# active time
	try_dash(action, context, AttackDashData.DashPhase.ACTIVE)

	await get_tree().create_timer(action.timing.active_time).timeout

	# backswing
	try_dash(action, context, AttackDashData.DashPhase.BACKSWING)

	await get_tree().create_timer(action.timing.backswing).timeout
	# unlock movement
	if locked_movement:
		movement_component.enable_movement()

func try_dash(
		action: AttackAction,
		context: AttackContextData,
		phase: AttackDashData.DashPhase
) -> void:
	if action.dash:
		if action.dash.dash_phase == phase:
			var movement: AttackDashData = action.dash

			if movement.dash_distance <= 0:
				return

			context.initiator.movement_component.dash_to(
					context.direction,
					movement.dash_distance,
					movement.dash_duration,
					movement.dash_curve
			)
