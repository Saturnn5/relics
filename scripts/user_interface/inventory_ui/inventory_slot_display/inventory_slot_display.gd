class_name InventorySlotDisplay extends Control

@export var slot_scene: PackedScene

@onready var grid: GridContainer = $Panel/GridContainer

var inventory: Inventory

func set_inventory(inv: Inventory):
	# disconnect previous inventory's signal
	if inventory != null:
		if inventory.inventory_changed.is_connected(_on_inventory_changed):
			inventory.inventory_changed.disconnect(_on_inventory_changed)

	inventory = inv
	inventory.inventory_changed.connect(_on_inventory_changed)

	rebuild()

func _on_inventory_changed() -> void:
	if inventory == null:
		return
	if grid.get_child_count() != inventory.slots.size():
		rebuild()
	else:
		refresh()

func rebuild():
	for c in grid.get_children():
		c.queue_free()

	for i in range(inventory.slots.size()):
		var slot_ui: InventorySlotUI = slot_scene.instantiate()

		grid.add_child(slot_ui)

		slot_ui.initialize(
				inventory,
				i
		)

func refresh():
	for child in grid.get_children():
		child.refresh()
