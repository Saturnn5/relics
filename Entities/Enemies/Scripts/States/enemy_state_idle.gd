class_name EnemyStateIdle extends State

@export_category("AI")
@export var state_duration_min : float = 0.5
@export var state_duration_max : float = 1.5

@onready var wander : State = $"../Wander"

var _timer : float = 0.0

@onready var movement_component : MovementComponent = $"../../MovementComponent"

# called on enter state
func enter() -> void:
	_timer = randf_range(state_duration_min, state_duration_max)

# called on exit state
func exit() -> void:
	pass

# called every update
func process(delta : float) -> State:
	_timer -= delta
	if _timer <= 0:
		return wander
	return null

# called for physics
func physics(_delta : float) -> State:
	return null
