class_name ShopInteraction extends Interaction

func _init() -> void:
	display_name = "Shop" 

func can_interact(_entity: Entity, target: Entity) -> bool:
	return target.has_node("ShopComponent")

func execute(
		entity: Entity,
		target: Entity
) -> void:
	var shop: ShopComponent = target.get_node_or_null("ShopComponent")
	
	if shop == null: return
	
	shop.open_shop(entity)
