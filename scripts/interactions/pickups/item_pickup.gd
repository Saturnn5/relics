class_name ItemPickup extends Interactable

@export var item: ItemData
@export var quantity: int = 1

var stop_monitoring: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $"Control/Count"

func _ready() -> void:
	refresh()

func initialize(
		p_item: ItemData,
		p_quantity: int
) -> void:
	item = p_item
	quantity = p_quantity

	refresh()

func refresh() -> void:
	if item:
		sprite.texture = item.icon
	if quantity:
		label.text = str(quantity)
		$CollisionShape2D.shape.radius = 8 + sqrt(quantity)


func interact(entity: Entity) -> void:
	var inventory: InventoryComponent = entity.inventory_component

	if inventory == null:
		return

	if inventory.pickup_item(item, quantity):
		queue_free()

func _process(_delta: float) -> void:
	if stop_monitoring: return
	
	var overlaps: Array[Area2D] = get_overlapping_areas()
	
	for area in overlaps:
		if area is ItemPickup:
			if item.id == area.item.id:
				# if the other item is already being consumed, ignore it
				if area.stop_monitoring:
					return
				# update with the consumed item
				quantity += area.quantity
				refresh()
				# mark the other item as being consumed and delete it
				area.stop_monitoring = true
				area.queue_free()