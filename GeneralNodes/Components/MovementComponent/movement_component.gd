class_name MovementComponent extends Node

@export var move_speed : float = 100.0
@export var acceleration : float = 12.0
@export var friction : float = 18.0

var velocity : Vector2 = Vector2.ZERO
var is_locked : bool = false
var is_attacking : bool = false
var do_move : bool = true

@onready var player : CharacterBody2D = $".."

func move(direction : Vector2, delta : float) -> void:
	if is_locked == true:
		return
	
	var target_velocity : Vector2 = direction * move_speed
		
	velocity = velocity.lerp(
		target_velocity,
		acceleration * delta
	)

func _process(delta: float) -> void:
	if is_attacking:
		velocity -= velocity * friction * delta / 4
		return
	if (player.direction == Vector2.ZERO && is_locked == false) || !do_move:
		velocity -= velocity * friction * delta

func dash(direction : Vector2, speed : float):
	velocity = direction.normalized() * speed

func lock_movement() -> void:
	is_locked = true

func unlock_movement() -> void:
	is_locked = false

func disable_movement() -> void:
	do_move = false

func enable_movement() -> void:
	do_move = true

func start_attacking() -> void:
	is_attacking = true

func stop_attacking() -> void:
	is_attacking = false