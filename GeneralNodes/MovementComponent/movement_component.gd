class_name MovementComponent extends Node

@export var move_speed : float = 100.0
@export var acceleration : float = 12.0
@export var friction : float = 18.0

var velocity : Vector2 = Vector2.ZERO
var movement_locked : bool = false

@onready var player : CharacterBody2D = $".."

func move(direction : Vector2, delta : float) -> void:
	if movement_locked == true:
		return
	
	var target_velocity : Vector2 = direction * move_speed
		
	velocity = velocity.lerp(
		target_velocity,
		acceleration * delta
	)

func _process(delta: float) -> void:
	if player.direction == Vector2.ZERO && movement_locked == false:
		velocity -= velocity * friction * delta

func dash(direction : Vector2, speed : float):
	velocity = direction.normalized() * speed 

func lock_movement() -> void:
	movement_locked = true

func unlock_movement() -> void:
	movement_locked = false