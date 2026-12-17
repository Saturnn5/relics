class_name PlayerControllerComponent extends ControllerComponent

func _process(_delta: float) -> void:
	if InputManager.can_process_input(InputManager.InputGroup.MOVEMENT):
		action_buffer.move_direction = Input.get_vector(
				"move left",
				"move right",
				"move up",
				"move down"
		)
	else:
		action_buffer.move_direction = Vector2.ZERO

	action_buffer.aim_direction = (
			get_viewport().get_mouse_position()
			- entity.global_position
	).normalized()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("lmb"):
		if InputManager.can_process_input(
				InputManager.InputGroup.COMBAT
		):
			action_buffer.push(Action.Type.ATTACK)

	elif event.is_action_pressed("dash"):
		if InputManager.can_process_input(
				InputManager.InputGroup.MOVEMENT
		):
			action_buffer.push(Action.Type.DASH)

	elif event.is_action_pressed('interact'):
		if InputManager.can_process_input(
				InputManager.InputGroup.INTERACTION
		):
			action_buffer.push(Action.Type.INTERACT)
