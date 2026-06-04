class_name EnemyStateWander extends State

@onready var movement_component : MovementComponent = $"../../MovementComponent"

func _ready():
	state_type = StateType.Type.WALK

func process(delta: float) -> int:
	movement_component.move(
		action_buffer.move_direction,
		delta
	)

	# transitions only
	if action_buffer.consume(Action.Type.ATTACK):
		return StateType.Type.ATTACK

	return StateType.Type.NULL
