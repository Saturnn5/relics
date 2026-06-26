class_name ItemPickup extends Interactable

@export var item : ItemData
@export var quantity : int = 1

@onready var sprite : Sprite2D = $Sprite2D

func _ready() -> void:
	refresh()

func set_item(p_item : ItemData) -> void:
	item = p_item
	refresh()

func refresh() -> void:
	if item:
		sprite.texture = item.icon

func interact(entity : Entity) -> void:
	var inventory : InventoryComponent = entity.get_node_or_null("InventoryComponent")
	
	if inventory == null:
		return
	
	if inventory.pickup_item(item, quantity):
		queue_free()
