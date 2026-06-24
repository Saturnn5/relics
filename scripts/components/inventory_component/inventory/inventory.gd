class_name Inventory extends Node

signal inventory_changed

var slots : Array[InventorySlot]
var num_slots : int

func _init(
	size : int
) -> void:
	num_slots = size
	
	slots.resize(num_slots)

func add_item(
	item : ItemData,
	quantity : int
) -> bool:
	var slot : InventorySlot
	
	for i in slots.size():
		slot = slots[i]
		
		if slot == null:
			continue
		
		if !slot.accepts(item):
			continue
		
		# check if slot is empty
		if slot.item == null:
			# if so, check if it can fit in one slot
			if quantity <= item.max_stack:
				# if so, put it in the slot
				set_slot(i, quantity, item)
				
				return	true
			else:
				# if not, fill the slot and add again with what's left
				set_slot(i, item.max_stack, item)
				
				return add_item(item, quantity - item.max_stack)
		# if slot is not empty, check if the items can stack
		elif slot.item.id == item.id:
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

func remove_item(
	item : ItemData,
	quantity : int,
) -> bool:
	var slot : InventorySlot
	var slot_quantity : int
	var difference : int
	
	for i in slots.size():
		slot = slots[i]
		if slot == null or slot.item == null:
			continue
		
		if slot.item.id != item.id:
			continue

		slot_quantity = slot.quantity
		# difference is how much of the item is left in the slot
		difference = slot_quantity - quantity

		# check if items remain
		if difference > 0:
			# if so, update quantity with the leftover
			set_slot(i, difference, item)
			
			return true
		
		# if not, empty the slot
		empty_slot(i)
		
		# check if more items are needed to be removed
		if difference < 0:
			# if so, remove again with what's left
			remove_item(item, -difference)
		else:
			return true
			
	return false

func find_item(
	id : int
) -> int:
	var slot : InventorySlot
	
	for i in slots.size():
		slot = slots[i]
		
		if slot == null or slot.item == null:
			continue
		
		if slot.id == id:
			return i
	
	return -1

func set_slot(
	index : int,
	quantity : int,
	item : ItemData
) -> void:
	var slot : InventorySlot = slots[index]

	if slot.item.id == item.id:
		var diff : int = slots[index].quantity - quantity
	
		if diff > 0:
			on_item_removed(item, diff)
		elif diff < 0:
			on_item_added(item, diff)
		else:
			return
	else:
		on_item_removed(slot.item, slot.quantity)
		on_item_added(item, quantity)

	slot.item = item
	slot.quantity = quantity
	
	inventory_changed.emit()

func empty_slot (
	index : int
) -> void:
	var slot: InventorySlot = slots[index] 
	
	slot.item = null
	slot.quantity = 0

	on_item_removed(slot.item, slot.quantity)

	inventory_changed.emit()

func change_inventory_size(
	change : int
) -> void:
	var old_size := slots.size()
	
	num_slots += change
	
	slots.resize(num_slots)
	
	for i in range(old_size, num_slots):
		slots[i] = null
	
	inventory_changed.emit()

func add_slot(
	type : InventorySlot.SlotType
) -> void:
	var slot: InventorySlot = InventorySlot.new(type, null, 0)
	
	slots.append(slot)
	num_slots += 1
	
	inventory_changed.emit()
	
func remove_slot(
	type : InventorySlot.SlotType
) -> bool:
	for i in slots.size():
		if slots[i].slot_type == type:
			slots.remove_at(i)
			num_slots -= 1
			
			return true
	
	return false
			
func on_item_added(
	_item : ItemData,
	_quantity : int
) -> void:
	pass

func on_item_removed(
	_item : ItemData,
	_quantity : int
) -> void:
	pass