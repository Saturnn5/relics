class_name InventorySlotDisplay extends Control

@export var slot_scene: PackedScene

@onready var grid: GridContainer = $Panel/GridContainer

var inventory: Inventory

func set_inventory(inv: Inventory):
	# disconnect previous inventory's signal
	if inventory != null:
		if inventory.inventory_changed.is_connected(rebuild):
			inventory.inventory_changed.disconnect(rebuild)

	inventory = inv
	inventory.inventory_changed.connect(rebuild)

	rebuild()

func rebuild():
	for c in grid.get_children():
		c.queue_free()

	for i in range(inventory.slots.size()):
		var slot_ui := slot_scene.instantiate()

		grid.add_child(slot_ui)

		slot_ui.initialize(
				inventory,
				i
		)
# unused
func refresh():
	for child in grid.get_children():
		child.refresh()
