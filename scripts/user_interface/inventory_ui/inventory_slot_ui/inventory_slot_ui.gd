class_name InventorySlotUI extends Control

@export var tooltip_scene: PackedScene = preload("res://scripts/user_interface/inventory_ui/item_tooltip/item_tooltip.tscn")

var inventory: Inventory
var slot_index: int

@onready var bg: Panel = $Background
@onready var icon: TextureRect = $Background/Icon
@onready var count_label: Label = $Background/Count

func initialize(
		p_inventory: Inventory,
		index: int
) -> void:
	inventory = p_inventory
	slot_index = index

	refresh()

func refresh() -> void:
	var slot: InventorySlot = inventory.slots[slot_index]

	if slot.is_empty():
		icon.texture = null
		count_label.text = ""
		tooltip_text = ""
		return

	icon.texture = slot.item.icon

	if slot.item.max_stack > 1:
		count_label.text = str(slot.quantity)
	else:
		count_label.text = ""
	
	tooltip_text = slot.item.display_name

func _make_custom_tooltip(_for_text: String) -> Object:
	if DragManager.active:
		return null

	var slot: InventorySlot = inventory.slots[slot_index]
	if slot == null or slot.is_empty() or slot.item == null:
		return null

	var tooltip: ItemTooltip = tooltip_scene.instantiate()
	tooltip.setup(slot.item, inventory is ShopInventory, slot.custom_cost)
	return tooltip

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			accept_event()

			if DragManager.active:
				accept_item()
			else:
				begin_drag()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			accept_event()

			if DragManager.active:
				drop_one_item()
			else:
				begin_drag_half()


func begin_drag() -> void:
	var slot: InventorySlot = inventory.slots[slot_index]

	if slot == null or slot.is_empty():
		return

	DragManager.start_drag(
			slot.item,
			slot.quantity,
			inventory,
			slot_index,
			slot.item.icon,
	)
	# used for removing items from slot immediately when drag begins
	inventory.empty_slot(slot_index)

func begin_drag_half() -> void:
	var slot: InventorySlot = inventory.slots[slot_index]

	if slot == null or slot.is_empty():
		return

	var amount_to_move = max(floori(slot.quantity * 0.5), 1)

	DragManager.start_drag(
			slot.item,
			amount_to_move,
			inventory,
			slot_index,
			slot.item.icon,
	)
	# remove items from slot immediately when drag begins
	inventory.set_slot(
			slot_index,
			slot.quantity - amount_to_move,
			slot.item
	)

func accept_item() -> void:
	var target_slot: InventorySlot = inventory.slots[slot_index]
	# prevent items from moving into a shop inventory, or moving around inside
	# implement selling?
	if inventory is ShopInventory:
		if DragManager.from_inventory is not ShopInventory:
			# reject dropping player items into shop slots
			DragManager.cancel_or_keep()
			DragManager.clear()
			return
		# doesn't allow for moving items in shop inventory
		DragManager.cancel_or_keep()
		DragManager.clear()
		return

	# CASE 1: put into empty slot
	if target_slot == null or target_slot.is_empty():
		# check if slot can hold item
		# if not, cancel drag
		if not target_slot.accepts(DragManager.item):
			DragManager.cancel_or_keep()
			DragManager.clear()
			return
		# check for transaction
		# if so, attempt to purchase item.
		if DragManager.from_inventory is ShopInventory:
			if ! _process_transaction(DragManager.quantity): return
		# move item into slot
		inventory.set_slot(slot_index, DragManager.quantity, DragManager.item)
		# update buffs
		_process_item_buffs(DragManager.item, DragManager.quantity, DragManager.from_inventory, 0)
		# end drag
		DragManager.clear()
		return

	# CASE 2: stack together
	if target_slot.item.id == DragManager.item.id:
		var target_slot_qty: int = target_slot.quantity
		var available_space: int = target_slot.item.max_stack - target_slot_qty
		# if there is no space, cancel drag
		if available_space <= 0:
			DragManager.cancel_or_keep()
			DragManager.clear()
			return
		# find amount to move
		var qty_to_transfer: int = min(DragManager.quantity, available_space)
		# check for transaction
		if DragManager.from_inventory is ShopInventory:
			if ! _process_transaction(qty_to_transfer): return
		# move item into slot
		inventory.set_slot(slot_index, target_slot_qty + qty_to_transfer, target_slot.item)
		# handle leftover
		var leftover: int = DragManager.quantity - qty_to_transfer
		var from_slot_qty: int = DragManager.from_inventory.slots[DragManager.from_index].quantity + leftover
		if leftover > 0:
			DragManager.from_inventory.set_slot(DragManager.from_index, from_slot_qty, DragManager.item)
		# update buffs
		_process_item_buffs(DragManager.item, qty_to_transfer, DragManager.from_inventory, target_slot_qty)
		#TODO: HANDLE LEFTOVER
		# end drag
		DragManager.clear()
		return

	# CASE 3: Swapping slots
	# check for transaction
	if DragManager.from_inventory is ShopInventory:
		# swapping isn't allowed with shops
		DragManager.cancel_or_keep()
		DragManager.clear()
		return
	# do the swap
	if target_slot.accepts(DragManager.item):
		# save old item
		var temp_item: ItemData = target_slot.item
		var temp_qty: int = target_slot.quantity
		# move drag item into slot
		inventory.set_slot(slot_index, DragManager.quantity, DragManager.item)
		# update buffs
		_process_item_buffs(DragManager.item, DragManager.quantity, DragManager.from_inventory, temp_qty, true)
		# pick up the old item
		DragManager.start_drag(
				temp_item,
				temp_qty,
				inventory,
				slot_index,
				temp_item.icon
		)

func drop_one_item() -> void:
	var target_slot: InventorySlot = inventory.slots[slot_index]
	# prevent items from moving into a shop inventory, or moving around inside
	if inventory is ShopInventory:
		if DragManager.from_inventory is not ShopInventory:
			# reject dropping player items into shop slots
			DragManager.cancel_or_keep()
			DragManager.clear()
			return
		# doesn't allow for moving items in shop inventory
		DragManager.cancel_or_keep()
		DragManager.clear()
		return

	# CASE 1: put into empty slot
	if target_slot == null or target_slot.is_empty():
		# check if slot can hold item
		# if not, cancel drag
		if not target_slot.accepts(DragManager.item):
			DragManager.cancel_or_keep()
			DragManager.clear()
			return
		# check for transaction
		# if so, attempt to purchase item.
		if DragManager.from_inventory is ShopInventory:
			if ! _process_transaction(1): return
		# move item into slot and remove one from drag
		inventory.set_slot(slot_index, 1, DragManager.item)
		DragManager.remove_one_from_drag()
		return

	# CASE 2: stack together
	if target_slot.item.id == DragManager.item.id:
		var available_space: int = target_slot.item.max_stack - target_slot.quantity
		# if there is no space, cancel drag
		if available_space <= 0:
			DragManager.cancel_or_keep()
			DragManager.clear()
			return
		# check for transaction
		if DragManager.from_inventory is ShopInventory:
			if ! _process_transaction(1): return
		# move item into slot and update drag
		inventory.set_slot(slot_index, target_slot.quantity + 1, target_slot.item)
		DragManager.remove_one_from_drag()

func _process_transaction(quantity: int) -> bool:
	var shop_inv: ShopInventory = DragManager.from_inventory as ShopInventory
	var economy: EconomyComponent = _get_buyer_economy()
	# gets the custom cost override from the target slot
	var from_slot: InventorySlot = DragManager.from_inventory.slots[DragManager.from_index]
	var custom_cost: int = from_slot.custom_cost if from_slot != null else -1
	# if transaction fails, cancel drag
	if not shop_inv.purchase_dragged_item(DragManager.item, quantity, economy, custom_cost):
		DragManager.cancel_or_keep()
		DragManager.clear()
		return false
	return true

func _get_buyer_economy() -> EconomyComponent:
	if inventory.inventory_component != null && inventory.inventory_component.owner_entity != null:
		return inventory.inventory_component.owner_entity.get_economy_component()
	return null

func _process_item_buffs(
		item: ItemData,
		quantity: int,
		from_inventory: Inventory,
		quantity_in_slot: int,
		swap: bool=false
) -> void:
	# if not moving from an inventory with component, ignore
	if from_inventory.inventory_component != null:
		# remove buffs for items in slot
		if quantity_in_slot > 0 || swap:
			from_inventory.inventory_component.remove_item_buffs(item, quantity_in_slot, inventory)
	# apply buffs for all items now in slot
	_process_item_buff_changes(item, quantity + quantity_in_slot, from_inventory)

func _process_item_buff_changes(
		item: ItemData,
		quantity: int,
		from_inventory: Inventory
) -> void:
	# BUFF REMOVAL
	# if not moving from an inventory with component, ignore
	if from_inventory.inventory_component != null:
		# if moving into shop, always remove all buffs.
		# if moving from player inventory to player inventory,
		# check if inventory is equipment or rune,
		# then check if from and to inventories differ.
		if inventory is ShopInventory and from_inventory is not ShopInventory:
			from_inventory.inventory_component.remove_item_relic_buffs(
					item,
					quantity
			)
		if from_inventory is EquipmentInventory and inventory is not EquipmentInventory:
			from_inventory.inventory_component.remove_item_equipment_buffs(
					item,
					quantity,
					from_inventory
			)
		if from_inventory is RuneInventory and inventory is not RuneInventory:
			from_inventory.inventory_component.remove_item_rune_buffs(
					item,
					quantity,
					from_inventory
			)
	# BUFF APPLICATION
	# if not moving into an inventory with component, ignore
	if inventory.inventory_component != null:
		# apply buffs
		if inventory is MainInventory or inventory is EquipmentInventory or inventory is RuneInventory:
			if from_inventory is not MainInventory and from_inventory is not EquipmentInventory and from_inventory is not RuneInventory:
				# on item added runs checks for all three types (relic, equipment, rune)
				inventory.inventory_component.apply_item_relic_buffs(
						item,
						quantity
				)
		if inventory is EquipmentInventory and from_inventory is not EquipmentInventory:
			inventory.inventory_component.apply_item_equipment_buffs(
					item,
					quantity,
					inventory
			)
		if inventory is RuneInventory and from_inventory is not RuneInventory:
			inventory.inventory_component.apply_item_rune_buffs(
					item,
					quantity,
					inventory
			)
