class_name StateDash extends State

func enter() -> void:
	owner_entity.get_movement_component().dash_to(	buffered_action.direction)

