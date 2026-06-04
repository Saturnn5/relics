class_name EnemyStateIdle extends State

var timer : float = 0.0

func _ready():
	state_type = StateType.Type.IDLE

func enter():
	timer = randf_range(0.5, 1.5)

func process(delta: float) -> int:

	timer -= delta
	if timer <= 0:
		return StateType.Type.WALK

	if action_buffer.consume(Action.Type.ATTACK):
		return StateType.Type.ATTACK

	return StateType.Type.NULL