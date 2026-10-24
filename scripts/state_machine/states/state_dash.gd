class_name StateDash extends State

@onready var movement_component : MovementComponent = $"../../MovementComponent"

func _ready() -> void:
	state_type = StateType.Type.DASH

func enter() -> void:
	movement_component.dash_to(
		action_buffer.aim_direction,
	)

func process(_delta : float) -> int:
	if movement_component.is_dashing:
		return StateType.Type.NULL

	if action_buffer.move_direction != Vector2.ZERO:
		return StateType.Type.WALK

	return StateType.Type.IDLE
