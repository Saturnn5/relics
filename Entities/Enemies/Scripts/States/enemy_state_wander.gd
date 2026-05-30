class_name EnemyStateWander extends State

@export var wander_speed : float = 20.0
@export var dash_duration : float = 0.5

@export_category("AI")
@export var state_duration_min : float = 0.5
@export var state_duration_max : float = 1.5

@onready var idle : State = $"../Idle"

var _timer : float = 0.0
var direction : Vector2

@onready var movement_component : MovementComponent = $"../../MovementComponent"

func _ready() -> void:
	state_type = StateType.Type.WALK

# called on enter state
func enter() -> void:
	_timer = randf_range(state_duration_min, state_duration_max)
	
	var angle : float = randf_range(0.0, TAU)
	direction = Vector2(cos(angle), sin(angle))

# called every update
func process(delta : float) -> int:
	_timer -= delta
	if _timer <= 0:
		return StateType.Type.IDLE
	
	movement_component.move(direction, delta)
	
	return StateType.Type.NULL
