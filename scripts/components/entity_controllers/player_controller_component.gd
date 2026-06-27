class_name PlayerControllerComponent extends ControllerComponent

func _process(_delta : float) -> void:
	action_buffer.move_direction = Input.get_vector(
		"a",
		"d",
		"w",
		"s"
	)

	action_buffer.aim_direction = (
		get_viewport().get_mouse_position()
		- entity.global_position
	).normalized()
	

func _unhandled_input(event : InputEvent) -> void:
	if event.is_action_pressed("lmb"):
		# Don't shoot if the player is dropping an item into the world
		if !DragManager.active:
			action_buffer.push(Action.Type.ATTACK)
	
	if event.is_action_pressed("dash"):
		action_buffer.push(Action.Type.DASH)
	
	if event.is_action_pressed('e'):
		action_buffer.push(Action.Type.INTERACT)
