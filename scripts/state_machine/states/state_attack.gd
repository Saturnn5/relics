class_name StateAttack extends State

var queued_attack: bool = false

@onready var attack_component: AttackComponent = $"../../AttackComponent"

func _ready() -> void:
	state_type = StateType.Type.ATTACK
	
	allowed_input_groups = [
		#InputManager.InputGroup.MOVEMENT,
		InputManager.InputGroup.COMBAT
	]
	
	consumed_input_groups = [
		InputManager.InputGroup.MOVEMENT,
		InputManager.InputGroup.UI,
		InputManager.InputGroup.INTERACTION
	]

func enter() -> void:
	queued_attack = false

	attack_component.attack(
			action_buffer.aim_direction
	)

func process(_delta: float) -> int:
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

	return StateType.Type.IDLE
