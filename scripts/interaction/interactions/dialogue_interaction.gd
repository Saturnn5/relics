class_name DialogueInteraction extends Interaction

func _init() -> void:
	display_name = "Talk" 

func can_interact(_entity: Entity, target: Entity) -> bool:
	return target.has_node("DialogueComponent")

func execute(
		entity: Entity,
		target: Entity
) -> void:
	var dialogue: DialogueComponent = target.get_node_or_null("DialogueComponent")
	
	if dialogue == null: return
	
	dialogue.start_dialogue(entity)