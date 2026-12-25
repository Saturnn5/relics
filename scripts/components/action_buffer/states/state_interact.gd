class_name StateInteract extends State

func enter() -> void:
	owner_entity.get_interaction_component().start_interaction()
