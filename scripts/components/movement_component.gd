class_name MovementComponent extends EntityComponent

var acceleration: float
var friction: float
var attack_friction_multiplier: float

var velocity: Vector2
var direction: Vector2

var velocity_locked: bool
var is_attacking: bool
# time left in cooldown for dash
var dash_cooldown_timer: float
# time left in dash
var dash_timer: float

# Stat variables
var move_speed: float
var dash_distance: float
var dash_duration: float
var dash_cooldown: float
var dash_speed: float

var stats_component: StatsComponent

func _init(p_owner: Entity) -> void:
	super(p_owner)
	
	acceleration = 12.0
	friction = 18.0
	attack_friction_multiplier = 0.25
	
	velocity = Vector2.ZERO
	direction = Vector2.ZERO
	
	velocity_locked = false
	is_attacking = false
	
	dash_cooldown_timer = 0.0
	dash_timer = 0.0

static func get_dependencies() -> Array[GDScript]:
	return [StatsComponent]

func setup(dependencies: Array[Component]) -> void:
	stats_component = dependencies[0] as StatsComponent
	stats_component.on_stats_changed.connect(_on_stats_refreshed)

	_on_stats_refreshed()

func find_velocity(delta: float) -> Vector2:
	# dash cooldown
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer -= delta

	# dash handling
	if dash_timer > 0.0:
		dash_timer -= delta

		if dash_timer <= 0.0:
			dash_timer = 0
			dash_cooldown_timer = dash_cooldown
			enable_movement()
		return velocity
	
	# attack drag
	if is_attacking:
		velocity = velocity.move_toward(
				Vector2.ZERO,
				friction * attack_friction_multiplier * move_speed * delta
		)
		return velocity

	if not direction == Vector2.ZERO:
		velocity = velocity.lerp(
				direction * move_speed,
				clamp(acceleration * delta, 0.0, 1.0)
		)
	# only apply friction if no input
	else:
		velocity = velocity.move_toward(
				Vector2.ZERO,
				friction * move_speed * delta
		)
	
	return velocity

func dash(
		p_direction: Vector2,
		speed: float = dash_speed,
		duration: float = dash_duration
) -> void:
	if dash_cooldown_timer > 0.0:
		return

	if duration <= 0.0:
		return

	dash_timer = dash_duration
	
	set_direction(p_direction)
	velocity = direction * speed
	disable_movement()

func stop() -> void:
	velocity = Vector2.ZERO

func disable_movement() -> void:
	velocity_locked = true

func enable_movement() -> void:
	velocity_locked = false

func set_attacking() -> void:
	is_attacking = true

func unset_attacking() -> void:
	is_attacking = false

func set_direction(p_direction: Vector2) -> void:
	direction = p_direction.normalized()

func _on_stats_refreshed() -> void:
	move_speed = stats_component.get_movement_speed()
	dash_distance = stats_component.get_dash_distance()
	dash_speed = stats_component.get_dash_speed()
	dash_duration = 0.5 / maxf(dash_speed, 0.001)
	dash_cooldown = stats_component.get_dash_cooldown()
