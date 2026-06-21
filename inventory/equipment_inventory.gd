class_name EquipmentInventory extends Node

var slots : Array[InventoryEntry]
var num_slots : int

var MAX_SLOTS : int = 20

func _init(
	size : int
) -> void:
	num_slots = size
	
	slots = Array([], TYPE_OBJECT, "InventoryEntry", num_slots)

func add_item(
	item : ItemData,
	quantity : int
) -> bool:
	var slot : InventoryEntry
	
	for i in slots.size():
		slot = slots[i]
		# check if slot is empty
		if slot == null:
			# if so, check if it can fit in one slot
			if quantity <= item.max_stack:
				# if so, put it in the slot
				set_slot(i, quantity, item)
				return	true
			else:
				# if not, fill the slot and add again with what's left
				set_slot(i, item.max_stack, item)
				
				return add_item(item, quantity - item.max_stack)
		# if slot is not empty,
		else:
			# check if the items can stack
			if slot.item.id == item.id:
				# if so, check if the slot is full
				if slot.quantity >= item.max_stack:
					continue
				
				var sum : int = slot.quantity + quantity
				# if not, check if the item(s) can fit into the slot
				if sum <= item.max_stack:
					# if so, add it to the slot
					set_slot(i, sum, item)
					return true
				else:
					# if not, fill up the slot and add again with what's left
					set_slot(i, item.max_stack, item)
					
					return add_item(item, sum - item.max_stack)
	
	return false

func set_slot(
	index : int,
	quantity : int,
	item : ItemData
) -> void:
	slots[index] = InventoryEntry.new(
		item,
		quantity
	)

func remove_item(
	item : ItemData,
	quantity : int,
) -> bool:
	var slot : InventoryEntry
	var difference : int
	
	for i in slots.size():
		slot = slots[i]
		if slots[i] != null:
			if slot.item.id == item.id:
				# difference is how much of the item is left in the slot
				difference = slot.quantity - quantity
	
				# check if items remain
				if difference > 0:
					# if so, update quantity with the leftover
					set_slot(i, difference, item)
					return true
				else:
					# if not, empty the slot
					empty_slot(i)
				
				# check if more items are needed to be removed
				if difference < 0:
					# if so, remove again with what's left
					remove_item(item, -difference)
				else:
					return true
			
	return false

func empty_slot (
	index : int
) -> void:
	slots[index] = null

func find_item(
	id : int
) -> int:
	var slot : InventoryEntry
	for i in slots.size():
		slot = slots[i]
		
		if slot != null:
			if slot.id == id:
				return i
	
	return -1

func change_inventory_size(
	change : int
) -> void:
	num_slots += change
	
	slots = Array([], TYPE_OBJECT, "InventoryEntry", num_slots)