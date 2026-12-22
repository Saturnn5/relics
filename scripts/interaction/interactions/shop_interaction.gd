class_name ShopInteraction extends Interaction

var shop_component: ShopComponent

func _init(p_shop_component: ShopComponent) -> void:
	display_name = "Shop"
	shop_component = p_shop_component

func has_shop_interaction(available_interactions: Dictionary[Interaction, bool]) -> bool:
	for interaction in available_interactions.keys():
		if interaction is ShopInteraction:
			return true
	return false

func can_interact(
		_interaction_component: InteractionComponent,
		interactable_component: InteractableComponent
) -> bool:
	return interactable_component.has_interaction(self)

func execute(
		interaction_component: InteractionComponent,
		_interactable_component: InteractableComponent
) -> void:		
	shop_component.open_shop(interaction_component.owner_entity)
