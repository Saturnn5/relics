class_name StateDash extends State

@export var dash_distance : float = 40.0
@export var dash_duration : float = 0.15

var dash_timer : float

@onready var movement_component : MovementComponent = $"../../MovementComponent"

func _ready() -> void:
	state_type = StateType.Type.DASH

func enter() -> void:

	dash_timer = dash_duration

	movement_component.dash_to(
		action_buffer.aim_direction,
		dash_distance,
		dash_duration
	)

func process(delta : float) -> int:

	dash_timer -= delta

	if dash_timer > 0:
		return StateType.Type.NULL

	if action_buffer.move_direction != Vector2.ZERO:
		return StateType.Type.WALK

	return StateType.Type.IDLE
