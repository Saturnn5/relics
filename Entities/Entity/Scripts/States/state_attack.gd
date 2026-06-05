class_name StateAttack extends State

var queued_attack : bool = false

@onready var attack_component : AttackComponent = $"../../AttackComponent"

func _ready() -> void:
	state_type = StateType.Type.ATTACK

func enter() -> void:
	queued_attack = false

	attack_component.attack(
		action_buffer.aim_direction
	)

func process(_delta : float) -> int:
	if action_buffer.consume(Action.Type.DASH):
		return StateType.Type.DASH
	
	if action_buffer.consume(Action.Type.ATTACK):
		queued_attack = true

	if attack_component.attacking:
		return StateType.Type.NULL

	if queued_attack:
		queued_attack = false

		attack_component.attack(
			action_buffer.aim_direction
		)

		return StateType.Type.NULL

	if action_buffer.move_direction != Vector2.ZERO:
		return StateType.Type.WALK

	return StateType.Type.IDLE