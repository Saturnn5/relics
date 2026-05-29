class_name AttackSpawnSystem extends Node2D

var hitbox_scene : PackedScene
var projectile_scene : PackedScene

@onready var attack_component : AttackComponent = $".."

func _ready() -> void:
	hitbox_scene = attack_component.get_hitbox_scene()
	projectile_scene = attack_component.get_projectile_scene()

func spawn_hitbox(action : AttackAction) -> void:
	var data : AttackHitboxData = action.hitbox
	
	if data.is_projectile:
		_spawn_projectile(action)
	else:
		_spawn_static_hitbox(action)

func _spawn_static_hitbox(action : AttackAction) -> HittingBox:
	var hitbox : HittingBox = hitbox_scene.instantiate()
	add_child(hitbox)
	
	hitbox.initialize(
		action,
		attack_component.get_attack_direction_normalized()
	)
	
	return hitbox

func _spawn_projectile(action : AttackAction) -> HittingBox:
	var projectile : Projectile = projectile_scene.instantiate()
	projectile.global_position = attack_component.owner_entity.global_position
	get_tree().current_scene.add_child(projectile)
	
	projectile.initialize(
		action,
		attack_component.get_attack_direction_normalized()
	)

	# configure hitbox
	var hitbox : HittingBox = projectile.get_node("HittingBox")

	hitbox.initialize(
		action,
		attack_component.get_attack_direction_normalized()
	)

	# configure movement
	var move : ProjectileMovementComponent = projectile.get_node("ProjectileMovementComponent")

	move.setup(
		attack_component.get_attack_direction_normalized(),
		action.movement
	)
	
	return hitbox
