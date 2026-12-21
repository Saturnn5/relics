class_name StateWalk extends State

@onready var movement_component: MovementComponent = $"../../MovementComponent"

func _ready() -> void:
	super()
	state_type = StateType.Type.WALK

func process(_delta: float) -> int:
	var direction: Vector2 = action_buffer.move_direction
	
	movement_component.set_has_input(direction)
	
	if direction == Vector2.ZERO:
		return StateType.Type.IDLE

	movement_component.update_velocity(direction, _delta)
	return StateType.Type.NULL
