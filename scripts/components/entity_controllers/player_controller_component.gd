class_name PlayerControllerComponent extends ControllerComponent

func _process(_delta: float) -> void:
	action_buffer.move_direction = Input.get_vector(
			"move left",
			"move right",
			"move up",
			"move down"
	)

	action_buffer.aim_direction = (
			get_viewport().get_mouse_position()
			- entity.global_position
	).normalized()


func _unhandled_input(event: InputEvent) -> void:
	if not InputManager.is_layer_active(InputManager.InputLayer.GAMEPLAY):
		return

	if event.is_action_pressed("lmb"):
		action_buffer.push(Action.Type.ATTACK)

	elif event.is_action_pressed("dash"):
		action_buffer.push(Action.Type.DASH)

	elif event.is_action_pressed('interact'):
		action_buffer.push(Action.Type.INTERACT)
