class_name ItemPickup extends Component

@export var interaction_radius: float = 10.0

var item: ItemData
var quantity: int

var stop_monitoring: bool

var interaction_area: ItemPickupInteractionArea
var interactable_component: InteractableComponent

func _init(
		p_item: ItemData,
		p_quantity: int,
		position: Vector2
) -> void:
	item = p_item
	quantity = p_quantity
	stop_monitoring = false
	# build interactable component and interaction area
	interactable_component = InteractableComponent.new(
			[ItemPickupInteraction.new(item, quantity)]
	)
	interaction_area = ItemPickupInteractionArea.new(
			interactable_component, 
			interaction_radius, 
			item,
			quantity, 
			position
	)
	interactable_component.set_interaction_area(interaction_area)
	#visual = ItemPickupVisual.new(item.icon, quantity)
	
	interaction_area.on_interactable_entered.connect(check_merge)

func check_merge(area: InteractionArea) -> void:
	if area is not ItemPickupInteractionArea: return
	# if item ids don't match, ignore
	if item.id != area.item.id: return
	# the other item pickup is already merging, ignore
	if area.stop_monitoring: return
	# do merge
	area.stop_monitoring = true
	quantity += area.quantity
	area.set_count(quantity)
	area.queue_free()

func get_interaction_area() -> InteractionArea:
	return interaction_area

func set_position(position: Vector2) -> void:
	interaction_area.global_position = position