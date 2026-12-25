class_name StateAttack extends State

var queued_attack: bool = false

func _ready() -> void:
	super()
	
	state_type = StateType.Type.ATTACK
	
	input_layer_entry.allowed_input_groups = [
		#InputManager.InputGroup.MOVEMENT,
		InputManager.InputGroup.COMBAT
	]

	input_layer_entry.consumed_input_groups = [
		InputManager.InputGroup.MOVEMENT,
		InputManager.InputGroup.UI,
		InputManager.InputGroup.INTERACTION
	]

func enter() -> void:
	queued_attack = false

	owner_entity.get_attack_component().attack(
			action_buffer.aim_direction
	)

func process(_delta: float) -> int:
	var attack_component: AttackComponent = owner_entity.get_attack_component()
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
