class_name MovementComponent extends Node

@export var acceleration: float = 12.0
@export var friction: float = 18.0
@export var attack_friction_multiplier: float = 0.25

var velocity: Vector2 = Vector2.ZERO

var has_input: bool = false

var movement_enabled: bool = true
var is_attacking: bool = false
var is_dashing: bool = false

var dash_timer: float = 0.0

# Stat variables
var move_speed: float
var dash_distance: float
var dash_duration: float
var dash_cooldown: float
var dash_speed: float

var dash_cooldown_timer: float = 0.0

@onready var owner_entity: Entity = $".."
@onready var stats_component: StatsComponent = owner_entity.get_stats_component()

func _ready() -> void:
	await get_tree().process_frame
	stats_component.on_stats_changed.connect(_on_stats_refreshed)
	_on_stats_refreshed()

func update_velocity(direction: Vector2, delta: float) -> void:
	if ! movement_enabled:
		return

	var target_velocity: Vector2 = direction * move_speed

	velocity = velocity.lerp(
			target_velocity,
			clamp(acceleration * delta, 0.0, 1.0)
	)

func update(delta: float) -> Vector2:
	# dash cooldown
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer -= delta

	# dash handling
	if is_dashing:
		dash_timer -= delta

		if dash_timer <= 0.0:
			end_dashing()
		return velocity
	
	# attack drag
	if is_attacking:
		velocity = velocity.move_toward(
				Vector2.ZERO,
				friction * attack_friction_multiplier * move_speed * delta
		)
		return velocity

	# only apply friction if no input
	if !has_input:
		velocity = velocity.move_toward(
				Vector2.ZERO,
				friction * move_speed * delta
		)
	
	return velocity

func dash(
		direction: Vector2,
		speed: float=dash_speed,
		duration: float=dash_duration
) -> void:
	if dash_cooldown_timer > 0.0:
		return

	if duration <= 0.0:
		return

	start_dashing()

	dash_timer = duration
	velocity = direction.normalized() * speed

func dash_to(
		direction: Vector2,
		distance: float=dash_distance,
		duration: float=dash_duration,
		curve: Curve=null
) -> void:
	if distance <= 0.0 || duration <= 0.0 || dash_cooldown_timer > 0.0:
		return

	# no curve -> use simple velocity dash
	if curve == null:
		var speed: float = distance / duration
		dash(direction, speed, duration)
		return

	# curve supplied -> perform curved movement dash
	start_dashing()

	direction = direction.normalized()

	var elapsed: float = 0.0
	var previous_offset: float = 0.0

	while elapsed < duration:

		var delta: float = get_physics_process_delta_time()
		elapsed += delta

		var t: float = clamp(
				elapsed / duration,
				0.0,
				1.0
		)

		var curve_t: float = curve.sample_baked(t)

		var current_offset: float = distance * curve_t

		var frame_distance: float = (
				current_offset
				- previous_offset
		)

		previous_offset = current_offset

		var motion: Vector2 = (
				direction
				* frame_distance
		)

		var collision: KinematicCollision2D = owner_entity.move_and_collide(
				motion
		)

		if collision:
			break

		await get_tree().physics_frame

	end_dashing()

func add_impulse(force: Vector2) -> void:
	velocity += force

func stop() -> void:
	velocity = Vector2.ZERO

func disable_movement() -> void:
	movement_enabled = false

func enable_movement() -> void:
	movement_enabled = true

func set_attacking() -> void:
	is_attacking = true

func unset_attacking() -> void:
	is_attacking = false

func start_dashing() -> void:
	is_dashing = true
	disable_movement()
	# set the cooldown
	dash_cooldown_timer = dash_cooldown

func end_dashing() -> void:
	is_dashing = false
	enable_movement()

func set_has_input(direction: Vector2) -> void:
	has_input = direction != Vector2.ZERO

func _on_stats_refreshed() -> void:
	move_speed = stats_component.get_movement_speed()
	dash_distance = stats_component.get_dash_distance()
	dash_speed = stats_component.get_dash_speed()
	dash_duration = 0.5 / maxf(dash_speed, 0.001)
	dash_cooldown = stats_component.get_dash_cooldown()
