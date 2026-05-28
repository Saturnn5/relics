class_name Projectile extends Node2D

@onready var hitbox : HittingBox = $HittingBox
@onready var movement : ProjectileMovementComponent = $ProjectileMovementComponent
@onready var lifetime : Node = hitbox.lifetime_component

var attack_action : AttackAction

func initialize(
	p_attack_action : AttackAction,
	p_direction : Vector2,
) -> void:
	print("projectile initialized")
	attack_action = p_attack_action
	
	hitbox.initialize(
		attack_action,
		p_direction
	)
	lifetime.start_lifetime(attack_action.movement.duration)

	if attack_action.movement != null and attack_action.movement.movement_type != AttackMovementData.MovementType.NONE:
		movement.setup(p_direction, attack_action.movement)
	else:
		movement.set_process(false)
