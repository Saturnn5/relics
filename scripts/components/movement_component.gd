class_name MovementComponent extends Node

@export var move_speed : float = 0
@export var acceleration : float = 12.0
@export var friction : float = 18.0
@export var attack_friction_multiplier : float = 0.25

var velocity : Vector2 = Vector2.ZERO

var has_input := false

var movement_enabled : bool = true
var is_attacking : bool = false
var is_dashing : bool = false

var dash_timer : float = 0.0

@onready var owner_entity : Entity = $".."
@onready var stats_component: StatsComponent = owner_entity.get_node("StatsComponent")

func _ready() -> void:
	stats_component.stats_refreshed.connect(_on_stats_refreshed)
	await get_tree().process_frame
	_on_stats_refreshed()

func move(direction : Vector2, delta : float) -> void:
	if !movement_enabled:
		return

	has_input = direction != Vector2.ZERO
	var target_velocity : Vector2 = direction * move_speed

	velocity = velocity.lerp(
		target_velocity,
		acceleration * delta
	)
	
func update(delta : float) -> void:
	# Dash handling
	if is_dashing:
		dash_timer -= delta

		if dash_timer <= 0.0:
			end_dashing()
		return

	# Attack drag
	if is_attacking:
		velocity = velocity.move_toward(
			Vector2.ZERO,
			friction * attack_friction_multiplier * move_speed * delta
		)
		return

	# ONLY apply friction if no input
	if !has_input:
		velocity = velocity.move_toward(
			Vector2.ZERO,
			friction * move_speed * delta
		)

func dash(
	direction : Vector2,
	speed : float,
	duration : float = 0.2
) -> void:

	if duration <= 0.0:
		return

	start_dashing()

	dash_timer = duration
	velocity = direction.normalized() * speed

func dash_to(
	direction : Vector2,
	distance : float,
	duration : float = 0.2,
	curve : Curve = null
) -> void:
	if distance <= 0.0:
		return

	if duration <= 0.0:
		return

	# No curve -> use simple velocity dash
	if curve == null:
		var speed := distance / duration
		dash(direction, speed, duration)
		return

	# Curve supplied -> perform curved movement dash
	start_dashing()

	direction = direction.normalized()

	var elapsed : float = 0.0
	var previous_offset : float = 0.0

	while elapsed < duration:

		var delta := get_physics_process_delta_time()
		elapsed += delta

		var t : float = clamp(
			elapsed / duration,
			0.0,
			1.0
		)

		var curve_t : float = curve.sample_baked(t)

		var current_offset : float = distance * curve_t

		var frame_distance : float = (
			current_offset
			- previous_offset
		)

		previous_offset = current_offset

		var motion : Vector2 = (
			direction
			* frame_distance
		)

		var collision := owner_entity.move_and_collide(
			motion
		)

		if collision:
			break

		await get_tree().physics_frame

	end_dashing()

func add_impulse(force : Vector2) -> void:
	velocity += force

func stop() -> void:
	velocity = Vector2.ZERO

func disable_movement() -> void:
	movement_enabled = false

func enable_movement() -> void:
	movement_enabled = true

func start_attacking() -> void:
	is_attacking = true

func end_attacking() -> void:
	is_attacking = false

func start_dashing() -> void:
	is_dashing = true
	disable_movement()

func end_dashing() -> void:
	is_dashing = false
	enable_movement()

func _on_stats_refreshed() -> void:
	move_speed = stats_component.get_movement_speed()
