class_name EnemyStateAttack extends State

var queued : bool = false

@onready var attack_component : AttackComponent = $"../../AttackComponent"

func _ready():
	state_type = StateType.Type.ATTACK

func enter():
	queued = false
	attack_component.attack(action_buffer.aim_direction)

func process(_delta: float) -> int:
	# allow buffered follow-up attacks
	if action_buffer.consume(Action.Type.ATTACK):
		queued = true

	if !attack_component.attacking:			
		if queued:
			queued = false
			attack_component.attack(action_buffer.aim_direction)
			return StateType.Type.NULL

		# fallback transitions
		if action_buffer.move_direction != Vector2.ZERO:
			return StateType.Type.WALK

		return StateType.Type.IDLE

	return StateType.Type.NULL
