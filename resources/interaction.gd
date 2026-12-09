class_name Interaction extends Resource

@export var display_name: String = "" 

func can_interact(
		_entity: Entity,
		_target: Entity
) -> bool:
	return false

func execute(
		_entity: Entity,
		_target: Entity
) -> void:
	pass