class_name StateWalk extends State

@onready var movement_component : MovementComponent = $"../../MovementComponent"

func _ready() -> void:
	state_type = StateType.Type.WALK

func process(_delta : float) -> int:
	if action_buffer.consume(Action.Type.ATTACK):
		return StateType.Type.ATTACK
		
	if action_buffer.consume(Action.Type.DASH):
		return StateType.Type.DASH
		
	if action_buffer.move_direction == Vector2.ZERO:
		return StateType.Type.IDLE
	
	movement_component.move(action_buffer.move_direction, _delta)
	return StateType.Type.NULL