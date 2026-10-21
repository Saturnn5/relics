class_name InventoryComponent extends Node

var pickup : PackedScene = preload("res://scripts/pickups/item_pickup.tscn")

var main_inventory : MainInventory = MainInventory.new(20, self)
var rune_inventory : RuneInventory = RuneInventory.new(1, self)
var equipment_inventory : EquipmentInventory = EquipmentInventory.new(1, self)

var inventory_modifiers : Array[InventoryModifier]
# 
var equipment_buff_ids: Dictionary = {}

@onready var owner_entity : Entity = $".."

@onready var stats_component: StatsComponent = owner_entity.get_node("StatsComponent")

func pickup_item(
	item : ItemData,
	quantity : int
) -> bool:
	return main_inventory.add_item(item, quantity)

func drop_item(
	item : ItemData,
	quantity : int
) -> bool:
	var result : bool
	var drop : ItemPickup
	
	if main_inventory.find_item(item.id) != -1:
		if main_inventory.remove_item(item, quantity):
			result = true	
	elif equipment_inventory.find_item(item.id) != -1:
		if equipment_inventory.remove_item(item, quantity):
			result = true
	else:
		result = rune_inventory.remove_item(item, quantity)
	
	if result:
		drop = pickup.instantiate()
		
		drop.set_item(item)
		drop.quantity = quantity
		return true
	
	return false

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
	print("equip item call")
	if !main_inventory.remove_item(item, quantity):
		return false

	if equipment_inventory.add_item(item, quantity):
		print("equip item call 2")
		apply_equipment_modifiers(item, quantity)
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
		remove_equipment_modifiers(item, quantity)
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

func on_item_added(
	item : ItemData,
	quantity : int,
	inventory : Inventory
) -> void:
	if item.equipment_data != null and inventory is EquipmentInventory:
		apply_equipment_modifiers(item, quantity)

func on_item_removed(
	item : ItemData,
	quantity : int,
	inventory : Inventory
) -> void:
	if item.equipment_data != null and inventory is EquipmentInventory:
		remove_equipment_modifiers(item, quantity)

func apply_equipment_modifiers(
	item : ItemData,
	quantity : int
) -> void:
	if item.equipment_data == null:
		return

	if not equipment_buff_ids.has(item.id):
		equipment_buff_ids[item.id] = []

	var buff_ids : Array = equipment_buff_ids[item.id]

	for i in range(quantity):
		for modifier in item.equipment_data.modifiers:
			var buff_id: int = stats_component.add_buff(modifier)
			buff_ids.append(buff_id)

	equipment_buff_ids[item.id] = buff_ids


func remove_equipment_modifiers(
	item : ItemData,
	quantity : int
) -> void:
	if not equipment_buff_ids.has(item.id):
		return

	var buff_ids: Array = equipment_buff_ids[item.id]
	var modifiers_per_item: int = item.equipment_data.modifiers.size()
	var buffs_to_remove: int = quantity * modifiers_per_item

	buffs_to_remove = min(buffs_to_remove, buff_ids.size())

	for i in range(buffs_to_remove):
		stats_component.remove_buff(buff_ids.pop_back())

	if buff_ids.is_empty():
		equipment_buff_ids.erase(item.id)
	else:
		equipment_buff_ids[item.id] = buff_ids
