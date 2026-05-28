class_name MovementComponent extends Node

@export var move_speed : float = 100.0
@export var acceleration : float = 12.0
@export var friction : float = 18.0

var velocity : Vector2 = Vector2.ZERO

var is_locked : bool = false
var is_attacking : bool = false
var do_move : bool = true
var is_dashing : bool = false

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
	if is_dashing:
		is_locked = true
	if is_attacking:
		velocity -= velocity * friction * delta / 4
		return
	if (player.direction == Vector2.ZERO && is_locked == false) || !do_move:
		velocity -= velocity * friction * delta

func dash(direction : Vector2, speed : float) -> void:
	velocity = direction.normalized() * speed

func dash_to(direction : Vector2, distance : float, duration : float, curve : Curve = null) -> void:
	if distance <= 0 or duration <= 0:
		return

	var elapsed := 0.0
	var start_pos := player.global_position

	while elapsed < duration:
		var delta := get_process_delta_time()
		elapsed += delta

		var t : Variant = clamp(elapsed / duration, 0.0, 1.0)

		if curve:
			t = curve.sample_baked(t)

		player.global_position = start_pos + direction * distance * t

		await get_tree().process_frame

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

func end_attacking() -> void:
	is_attacking = false

func start_dashing() -> void:
	is_dashing = true
	lock_movement()

func end_dashing() -> void:
	is_dashing = false
	unlock_movement()
