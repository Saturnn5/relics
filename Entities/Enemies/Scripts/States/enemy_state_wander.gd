class_name EnemyStateWander extends State

@export var wander_speed : float = 20.0
@export var dash_duration : float = 0.5

@export_category("AI")
@export var state_duration_min : float = 0.5
@export var state_duration_max : float = 1.5
@export var next : State

var _timer : float = 0.0
var direction : Vector2

@onready var movement_component : MovementComponent = $"../../MovementComponent"

# called on enter state
func enter() -> void:
	_timer = randf_range(state_duration_min, state_duration_max)
	
	var angle : float = randf_range(0.0, TAU)
	direction = Vector2(cos(angle), sin(angle))
	movement_component.dash(direction, wander_speed, dash_duration)

# called on exit state
func exit() -> void:
	pass

# called every update
func process(delta : float) -> State:
	_timer -= delta
	if _timer <= 0:
		return next
	return null

# called for physics
func physics(_delta : float) -> State:
	return null
