class_name AttackSpawnerSystem extends RefCounted

var attack_component: AttackComponent
var executor: AttackExecutorSystem

func _init(
		atk_comp: AttackComponent,
		exe_sys: AttackExecutorSystem
) -> void:
	attack_component = atk_comp
	executor = exe_sys

func spawn_hitbox(
		action: AttackAction,
		context: AttackContextData
) -> void:
	if action.hitbox.is_projectile:
		_spawn_projectile(action, context)
	else:
		_spawn_static_hitbox(action, context)

func _spawn_static_hitbox(
		action: AttackAction,
		context: AttackContextData
) -> HittingBox:
	var hitbox: HittingBox = HittingBox.new(action, context)

	hitbox.hit_target.connect(attack_component._on_hitbox_hit)
	hitbox.chain_ended.connect(attack_component._on_chain_ended)

	if action.hitbox.follow_mode == AttackHitboxData.FollowMode.NONE:
		attack_component.owner_entity.get_tree().current_scene.add_child(hitbox)
	elif action.hitbox.follow_mode == AttackHitboxData.FollowMode.INITIATOR:
		context.initiator.add_child(hitbox)

	# dash attacks can use spawn_anchor initiator to use updated initiator position
	# instead of where an attack/dash may have began
	if action.hitbox.spawn_anchor == AttackHitboxData.SpawnAnchor.ORIGIN:
		hitbox.global_position = context.origin
	elif action.hitbox.spawn_anchor == AttackHitboxData.SpawnAnchor.INITIATOR:
		hitbox.global_position = context.initiator.global_position

	hitbox.global_position += _rotate_offset(action.hitbox.offset, context.direction)

	if context.direction != Vector2.ZERO:
		hitbox.rotation = context.direction.angle()

	return hitbox

func _spawn_projectile(
		action: AttackAction,
		context: AttackContextData
) -> HittingBox:
	var projectile: Projectile = Projectile.new(
			action,
			context,
			self
	)

	if action.hitbox.follow_mode == AttackHitboxData.FollowMode.INITIATOR:
		context.initiator.add_child(projectile)
	else:
		attack_component.get_tree().current_scene.add_child(projectile)

	projectile.global_position = context.origin + _rotate_offset(action.hitbox.offset, context.direction)

	# configure hitbox
	var hitbox: HittingBox = projectile.hitbox

	hitbox.hit_target.connect(attack_component._on_hitbox_hit)
	hitbox.chain_ended.connect(attack_component._on_chain_ended)

	if context.direction != Vector2.ZERO:
		hitbox.rotation = context.direction.angle()

	return hitbox

func spawn_child_attack(
		spawn_data: AttackSpawnData,
		context: AttackContextData
) -> void:
	var direction: Vector2

	match spawn_data.direction_type:
		AttackSpawnData.DirectionType.INHERIT:
			direction = context.direction

		AttackSpawnData.DirectionType.ROTATED:
			direction = context.direction.rotated(
					deg_to_rad(spawn_data.angle_offset_degrees)
			)

		AttackSpawnData.DirectionType.ABSOLUTE:
			direction = spawn_data.absolute_direction.normalized()

	var spawn_context: AttackContextData = AttackContextData.new(
			context.initiator,
			direction,
			context.origin + _rotate_offset(spawn_data.offset, context.direction)
	)
	spawn_context.chain = context.chain

	if spawn_data.delay > 0:
		_spawn_child_attack_delayed.call_deferred(
				spawn_data,
				spawn_context
		)
	else:
		executor.execute_move(
				spawn_data.attack_move,
				spawn_context
		)

func _spawn_child_attack_delayed(
		spawn_data: AttackSpawnData,
		context: AttackContextData
) -> void:
	await attack_component.get_tree().create_timer(spawn_data.delay).timeout

	executor.execute_move(
			spawn_data.attack_move,
			context
	)

func _rotate_offset(
		offset: Vector2,
		direction: Vector2
) -> Vector2:
	return offset.rotated(direction.angle() - PI / 2)
	
