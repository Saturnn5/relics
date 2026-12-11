class_name Interaction extends Resource

@export var display_name: String = "" 
@export var icon: Texture2D = null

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