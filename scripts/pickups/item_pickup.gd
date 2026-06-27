class_name ItemPickup extends Interactable

@export var item : ItemData
@export var quantity : int = 1

@onready var sprite : Sprite2D = $Sprite2D
@onready var label : Label = $"Control/Count"

func _ready() -> void:
	refresh()

func initialize(
	p_item : ItemData,
	p_quantity : int
) -> void:
	item = p_item
	quantity = p_quantity
	
	refresh()

func refresh() -> void:
	if item:
		sprite.texture = item.icon
	if quantity:
		label.text = str(quantity)
		print(quantity)
		

func interact(entity : Entity) -> void:
	var inventory : InventoryComponent = entity.get_node_or_null("InventoryComponent")
	
	if inventory == null:
		return
	
	if inventory.pickup_item(item, quantity):
		queue_free()
