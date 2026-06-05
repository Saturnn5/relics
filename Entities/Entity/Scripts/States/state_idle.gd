class_name StateIdle extends State

func _ready() -> void:
	state_type = StateType.Type.IDLE

func process(_delta : float) -> int:
	if action_buffer.consume(Action.Type.ATTACK):
		return StateType.Type.ATTACK

	if action_buffer.consume(Action.Type.DASH):
		return StateType.Type.DASH

	if action_buffer.move_direction != Vector2.ZERO:
		return StateType.Type.WALK

	return StateType.Type.NULL