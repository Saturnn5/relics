class_name ItemPickup extends Interactable

@export var item: ItemData
@export var quantity: int

const scene: PackedScene = preload("res://scripts/interaction/interactables/pickups/item_pickup.tscn")

var stop_monitoring: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $"Control/Count"
@onready var collision_shape: CircleShape2D = ($CollisionShape2D.shape as CircleShape2D).duplicate()

func _ready() -> void:
	$CollisionShape2D.shape = collision_shape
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
		collision_shape.radius = 8 + sqrt(quantity)


func interact(entity: Entity) -> void:
	var inventory: InventoryComponent = entity.inventory_component

	if inventory == null:
		return

	var leftover: int = inventory.add_item(item, quantity)
	if leftover > 0:
		quantity = leftover
		refresh()
	else:
		queue_free()

func _process(_delta: float) -> void:
	if not item or not quantity: return
	# if this pickup is being merged, don't check to merge
	if stop_monitoring: return
	# check for merge
	var overlaps: Array[Area2D] = get_overlapping_areas()
	for area in overlaps:
		if area is ItemPickup:
			if item.id == area.item.id:
				# if the other item is already being merged, ignore it
				if area.stop_monitoring:
					return
				# update with the merged item
				quantity += area.quantity
				refresh()
				# mark the other item as being merged and delete it
				area.stop_monitoring = true
				area.queue_free()
	# check for split
	if quantity > item.max_stack:
		# find new pickup parameters
		var angle: float = RandomNumberGenerator.new().randf() * 2 * PI
		var distance: float = collision_shape.radius * 2.2
		var new_pickup_position: Vector2 = global_position + distance * Vector2.RIGHT.rotated(angle)
		var overflow_quantity: int = quantity - item.max_stack
		# create and initialize new pickup
		var new_pickup: ItemPickup = scene.instantiate()
		new_pickup.global_position = new_pickup_position
		new_pickup.stop_monitoring = true
		get_parent().add_child(new_pickup)
		new_pickup.initialize(item, overflow_quantity)
		# update values after split
		quantity = item.max_stack
		refresh()
		
