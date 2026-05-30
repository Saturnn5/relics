class_name EnemyStateIdle extends State

@export_category("AI")
@export var state_duration_min : float = 0.5
@export var state_duration_max : float = 1.5

var _timer : float = 0.0

@onready var movement_component : MovementComponent = $"../../MovementComponent"

func _ready() -> void:
	state_type = StateType.Type.IDLE

# called on enter state
func enter() -> void:
	_timer = randf_range(state_duration_min, state_duration_max)

# called every update
func process(delta : float) -> int:
	_timer -= delta
	if _timer <= 0:
		return StateType.Type.WALK
	return StateType.Type.NULL