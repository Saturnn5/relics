class_name Interaction extends Resource

@export var display_name: String = "" 
@export var icon: Texture2D = null

func can_interact(
		_interaction_component: InteractionComponent,
		_interactable_component: InteractableComponent
) -> bool:
	return false

func execute(
		_interaction_component: InteractionComponent,
		_interactable_component: InteractableComponent
) -> void:
	pass