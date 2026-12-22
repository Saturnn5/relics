class_name ItemPickupInteraction extends Interaction

var item: ItemData
var quantity: int

func _init(
		p_item: ItemData,
		p_quantity: int
) -> void:
	item = p_item
	quantity = p_quantity

func can_interact(
		_interaction_component: InteractionComponent,
		_interactable_component: InteractableComponent
) -> bool:
	return true

func execute(
		interaction_component: InteractionComponent,
		interactable_component: InteractableComponent
) -> void:
	var inventory: InventoryComponent = interaction_component.owner_entity.get_inventory_component()
	if inventory == null: return

	var leftover: int = inventory.add_item(item, quantity)
	if leftover > 0:
		quantity = leftover
	else:
		interactable_component.interaction_area.queue_free()