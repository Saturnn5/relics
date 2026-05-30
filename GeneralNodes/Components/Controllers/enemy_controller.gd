class_name EnemyController extends ControllerComponent

var direction : Vector2

func _process(_delta : float) -> void:

	action_buffer.move_direction = Input.get_vector(
		"a",
		"d",
		"w",
		"s"
	)

	direction = (
		get_viewport().get_mouse_position()
		- entity.global_position
	).normalized()


func _input(event : InputEvent) -> void:
	if event.is_action_pressed("lmb") : action_buffer.push(Action.Type.ATTACK, direction)
	if event.is_action_pressed("dash") : action_buffer.push(Action.Type.DASH, direction)