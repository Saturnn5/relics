class_name InventoryComponent extends Node

var main_inventory : MainInventory = MainInventory.new(20)
var rune_inventory : RuneInventory = RuneInventory.new(1)
var equipment_inventory : EquipmentInventory = EquipmentInventory.new(1)

var inventory_modifiers : Array[InventoryModifier]

@onready var owner_entity : Entity = $".."

func pickup_item(
	item : ItemData,
	quantity : int
) -> bool:
	return main_inventory.add_item(item, quantity)

func drop_item(
	item : ItemData,
	quantity : int
) -> bool:
	if main_inventory.find_item(item.id) != -1:
		return main_inventory.remove_item(item, quantity)
	elif equipment_inventory.find_item(item.id) != -1:
		return equipment_inventory.remove_item(item, quantity)
	return rune_inventory.remove_item(item, quantity)

func equip_rune(
	item : ItemData,
	quantity : int
) -> bool:
	if !main_inventory.remove_item(item, quantity):
		return false

	if rune_inventory.add_item(item, quantity):
		return true

	main_inventory.add_item(item, quantity)
	return false

func unequip_rune(
	item : ItemData,
	quantity : int
) -> bool:
	if !rune_inventory.remove_item(item, quantity):
		return false

	if main_inventory.add_item(item, quantity):
		return true

	rune_inventory.add_item(item, quantity)
	return false

func equip_item(
	item : ItemData,
	quantity : int
) -> bool:
	if !main_inventory.remove_item(item, quantity):
		return false

	if equipment_inventory.add_item(item, quantity):
		return true

	main_inventory.add_item(item, quantity)
	return false

func unequip_item(
	item : ItemData,
	quantity : int
) -> bool:
	if !equipment_inventory.remove_item(item, quantity):
		return false

	if main_inventory.add_item(item, quantity):
		return true

	equipment_inventory.add_item(item, quantity)
	return false

func get_item_count() -> int:
	return main_inventory.num_items + rune_inventory.num_items + equipment_inventory.num_items

func has_item(
	item : ItemData
) -> bool:
	return (
		main_inventory.find_item(item.id) != -1
		or rune_inventory.find_item(item.id) != -1
		or equipment_inventory.find_item(item.id) != -1
	)