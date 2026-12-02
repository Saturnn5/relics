class_name Inventory extends Node

signal inventory_changed

var slots: Array[InventorySlot]
var num_slots: int
var num_items: int

var inventory_component: InventoryComponent

func _init(
		size: int,
		parent: InventoryComponent=null
) -> void:
	num_slots = size
	inventory_component = parent

	for i in range(size):
		slots.append(
				InventorySlot.new(
						InventorySlot.SlotType.GENERIC
				)
		)

func add_item(
		item: ItemData,
		quantity: int
) -> bool:
	var slot: InventorySlot

	for i in range(slots.size()):
		slot = slots[i]

		if ! slot.accepts(item):
			continue

		# Empty slot
		if slot.is_empty():
			if quantity <= item.max_stack:
				set_slot(i, quantity, item)
				return true

			set_slot(i, item.max_stack, item)
			return add_item(item, quantity - item.max_stack)

		# Existing stack
		if slot.item.id != item.id:
			continue

		if slot.quantity >= item.max_stack:
			continue

		var total: int = slot.quantity + quantity

		if total <= item.max_stack:
			set_slot(i, total, item)
			return true

		set_slot(i, item.max_stack, item)
		return add_item(item, total - item.max_stack)
	return false

func remove_item(
		item: ItemData,
		quantity: int
) -> bool:
	var slot: InventorySlot

	for i in range(slots.size()):
		slot = slots[i]

		if slot.is_empty():
			continue

		if slot.item.id != item.id:
			continue

		var difference: int = slot.quantity - quantity

		if difference > 0:
			set_slot(i, difference, item)
			return true

		empty_slot(i)

		if difference < 0:
			return remove_item(item, -difference)

		return true

	return false

func find_item(
		id: int
) -> int:
	for i in range(slots.size()):
		var slot: InventorySlot = slots[i]

		if slot.is_empty():
			continue

		if slot.item.id == id:
			return i

	return -1

func set_slot(
		index: int,
		quantity: int,
		item: ItemData
) -> void:
	var slot: InventorySlot = slots[index]

	if quantity <= 0:
		empty_slot(index)
		return

	num_items += quantity - slot.quantity

	if slot.is_empty():
		on_item_added(item, quantity)

	elif slot.item.id == item.id:
		var diff: int = quantity - slot.quantity

		if diff > 0:
			on_item_added(item, diff)
		elif diff < 0:
			on_item_removed(item, -diff)

	else:
		on_item_removed(slot.item, slot.quantity)
		on_item_added(item, quantity)

	slot.item = item
	slot.quantity = quantity

	inventory_changed.emit()

func empty_slot(
		index: int
) -> void:
	var slot: InventorySlot = slots[index]

	if slot.is_empty():
		return

	num_items -= slot.quantity

	var removed_item: ItemData = slot.item
	var removed_quantity: int = slot.quantity

	slot.item = null
	slot.quantity = 0

	on_item_removed(removed_item, removed_quantity)

	inventory_changed.emit()

func add_slot(
		type: InventorySlot.SlotType=InventorySlot.SlotType.GENERIC
) -> void:
	slots.append(
			InventorySlot.new(type)
	)

	num_slots += 1

	inventory_changed.emit()

func remove_slot(
		type: InventorySlot.SlotType
) -> bool:
	for i in range(slots.size()):
		var slot: InventorySlot = slots[i]

		if slot.slot_type != type:
			continue

		# Don't delete occupied slots.
		if slot.item != null:
			continue

		slots.remove_at(i)
		num_slots -= 1

		inventory_changed.emit()

		return true

	return false

func on_item_added(
		item: ItemData,
		quantity: int,
) -> void:
	if inventory_component != null:
		inventory_component.on_item_added(item, quantity, self)

func on_item_removed(
		item: ItemData,
		quantity: int,
) -> void:
	if inventory_component != null:
		inventory_component.on_item_removed(item, quantity, self)
