class_name AttackSpawner extends Node2D

var hitbox_scene : PackedScene
var projectile_scene : PackedScene

@onready var attack_component : AttackComponent = $".."
@onready var executor : AttackExecutor = $"../AttackExecutor"

func _ready() -> void:
	hitbox_scene = attack_component.get_hitbox_scene()
	projectile_scene = attack_component.get_projectile_scene()

func spawn_hitbox(
	action : AttackAction,
	context : AttackContextData
) -> void:	
	if action.hitbox.is_projectile:
		_spawn_projectile(action, context)
	else:
		_spawn_static_hitbox(action, context)

func spawn_attack(
	spawn_data : AttackSpawnData,
	context : AttackContextData
) -> void:
	var direction : Vector2
	
	match spawn_data.direction_type:
		AttackSpawnData.DirectionType.INHERIT:
			direction = context.direction
			
		AttackSpawnData.DirectionType.ROTATED:
			direction = context.direction.rotated(
				deg_to_rad(spawn_data.angle_offset_degrees)
			)
			
		AttackSpawnData.DirectionType.ABSOLUTE:
			direction = spawn_data.absolute_direction.normalized()
	
	var spawn_context : AttackContextData = AttackContextData.new(
		context.initiator,
		direction,
		context.position + _rotate_offset(spawn_data.offset, context.direction)
	)
	
	if spawn_data.delay > 0:
		_spawn_attack_delayed.call_deferred(
			spawn_data, 
			spawn_context
		)
	else:	
		executor.execute_move(
			spawn_data.attack_move,
			spawn_context
		)

func _spawn_attack_delayed(
	spawn_data : AttackSpawnData,
	context : AttackContextData
) -> void:
	await get_tree().create_timer(spawn_data.delay).timeout

	executor.execute_move(
		spawn_data.attack_move,
		context
	)

func _spawn_static_hitbox(
	action : AttackAction,
	context : AttackContextData
) -> HittingBox:
	var hitbox : HittingBox = hitbox_scene.instantiate()
	
	hitbox.hit_target.connect(attack_component._on_hitbox_hit)
		
	if action.hitbox.follow_mode == AttackHitboxData.FollowMode.INITIATOR:
		context.initiator.add_child(hitbox)
	else:
		get_tree().current_scene.add_child(hitbox)
		
	hitbox.global_position = context.position + _rotate_offset(action.hitbox.offset, context.direction)

	hitbox.initialize(
		action,
		context
	)
	
	return hitbox

func _spawn_projectile(
	action : AttackAction,
	context : AttackContextData
) -> HittingBox:
	var projectile : Projectile = projectile_scene.instantiate()
	
	if action.hitbox.follow_mode == AttackHitboxData.FollowMode.INITIATOR:
		context.initiator.add_child(projectile)
	else:
		get_tree().current_scene.add_child(projectile)
	
	projectile.global_position = context.position + _rotate_offset(action.hitbox.offset, context.direction)
		
	projectile.initialize(
		action,
		context,
		self
	)

	# configure hitbox
	var hitbox : HittingBox = projectile.get_node("HittingBox")
	
	hitbox.hit_target.connect(attack_component._on_hitbox_hit)

	hitbox.initialize(
		action,
		context
	)

	# configure movement
	var move : ProjectileMovementComponent = projectile.get_node("ProjectileMovementComponent")

	move.setup(
		context.direction,
		action.movement
	)
	
	return hitbox

func _rotate_offset(
	offset : Vector2,
	direction : Vector2
) -> Vector2:
	return offset.rotated(direction.angle() - PI / 2)
