class_name ProjectileMovementComponent extends Node

var speed : float
var direction : Vector2
var duration : float

var elapsed : float = 0.0

var projectile : Projectile

func _ready() -> void:
	projectile = get_parent()

func setup(p_direction : Vector2, movement_data : AttackMovementData) -> void:
	direction = p_direction.normalized()
	speed = movement_data.speed
	duration = movement_data.duration

func _process(delta: float) -> void:
	elapsed += delta

func _physics_process(delta : float) -> void:
	if projectile == null || direction == Vector2.ZERO:
		return
	if (elapsed < duration):
		projectile.global_position += direction * speed * delta