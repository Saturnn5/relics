class_name MovementComponent extends Node

@export var move_speed : float = 100.0
@export var acceleration : float = 12.0
@export var friction : float = 18.0

var velocity : Vector2 = Vector2.ZERO
var dash_timer : float = 0.0

var is_locked : bool = false
var is_attacking : bool = false
var do_move : bool = true
var is_dashing : bool = false

@onready var owner_entity : Entity = $".."

func move(direction : Vector2, delta : float) -> void:
	if is_locked == true:
		return
	
	var target_velocity : Vector2 = direction * move_speed
		
	velocity = velocity.lerp(
		target_velocity,
		acceleration * delta
	)

func _process(delta: float) -> void:
	if dash_timer > 0:
		dash_timer -= delta
		if dash_timer <= 0:
			is_dashing = false
			unlock_movement()
		return
	
	if is_attacking:
		velocity -= velocity * friction * delta / 4
		return
	if (owner_entity.direction == Vector2.ZERO && !is_locked) || !do_move:
		velocity -= velocity * friction * delta

func dash(direction : Vector2, speed : float, duration : float = 0.2) -> void:
	start_dashing()
	dash_timer = duration
	velocity = direction.normalized() * speed

func attack_dash(direction: Vector2, distance: float, duration: float, curve: Curve = null) -> void:
	if distance <= 0 or duration <= 0:
		return

	start_dashing()

	direction = direction.normalized()

	var elapsed : float = 0.0
	var previous_offset : float = 0.0

	while elapsed < duration:
		var delta := get_process_delta_time()
		elapsed += delta

		var t : float = clamp(elapsed / duration, 0.0, 1.0)

		var curve_t : float = t
		if curve:
			curve_t = curve.sample_baked(t)

		# Total distance we SHOULD have traveled by now
		var current_offset : float = distance * curve_t

		# Movement for THIS frame only
		var frame_distance : float = current_offset - previous_offset
		previous_offset = current_offset

		var motion : Vector2 = direction * frame_distance

		var collision := owner_entity.move_and_collide(motion)

		if collision:
			break

		await get_tree().process_frame

	end_dashing()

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
	await get_tree().process_frame
	unlock_movement()
