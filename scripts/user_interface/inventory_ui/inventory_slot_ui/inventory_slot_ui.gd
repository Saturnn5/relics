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
				accept_item(1)
			else:
				begin_drag(0.5)

func begin_drag(
		percentage: float = 1
) -> void:
	var slot: InventorySlot = inventory.slots[slot_index]

	if slot == null or slot.is_empty():
		return
	# amount is percentage of slot quantity, at least 1
	var amount_to_move: int = max((int)(percentage * slot.quantity), 1)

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

func accept_item(
		quantity: int = DragManager.quantity,
		item: ItemData = DragManager.item,
		from_inventory: Inventory = DragManager.from_inventory
) -> void:
	var target_slot: InventorySlot = inventory.slots[slot_index]

	# CASE 1: put into empty slot
	if target_slot == null or target_slot.is_empty():
		# check if slot can hold item
		# if not, cancel drag
		if not target_slot.accepts(item):
			print("can't take it")
			DragManager.cancel_or_keep()
			DragManager.clear()
			return
		# buy/sell checks
		var from_shop: bool = from_inventory is ShopInventory
		if inventory is ShopInventory:
			if from_shop:
				# moving from shop to shop or same shop, block shop to shop movement
				if from_inventory != inventory:
					DragManager.cancel_or_keep()
					DragManager.clear()
					return
			else:
				# moving from player inventory to shop, process sell
				if !_process_sell(quantity, item, from_inventory):
					return
		# moving from shop to player inventory, process transaction
		elif from_shop:
			if ! _process_transaction(quantity):
				return
		# move item into slot
		inventory.set_slot(slot_index, quantity, item)
		DragManager.remove_from_drag(quantity)
		# update buffs
		_process_item_buffs(item, quantity, from_inventory, 0)
		return

	# CASE 2: stack together
	if target_slot.item.id == item.id:
		var target_slot_qty: int = target_slot.quantity
		var available_space: int = target_slot.item.max_stack - target_slot_qty
		# if there is no space, cancel drag
		if available_space <= 0:
			DragManager.cancel_or_keep()
			DragManager.clear()
			return
		# find amount to move
		var qty_to_transfer: int = min(quantity, available_space)
		# buy/sell checks
		var from_shop: bool = from_inventory is ShopInventory
		if inventory is ShopInventory:
			if from_shop:
				# moving from shop to shop or same shop, check if inventories match and then let it through
				if from_inventory != inventory:
					DragManager.cancel_or_keep()
					DragManager.clear()
					return
			else:
				# moving from player inventory to shop, process sell
				if !_process_sell(qty_to_transfer, item, from_inventory):
					return
		# moving from shop to player inventory, process transaction
		elif from_inventory is ShopInventory:
			if ! _process_transaction(qty_to_transfer): return
		# move item into slot
		inventory.set_slot(slot_index, target_slot_qty + qty_to_transfer, target_slot.item)
		# handle leftover
		# var leftover: int = quantity - qty_to_transfer
		DragManager.remove_from_drag(qty_to_transfer)
		# update buffs
		_process_item_buffs(item, qty_to_transfer, from_inventory, target_slot_qty)
		return

	# CASE 3: Swapping slots
	# check for transaction
	if from_inventory is ShopInventory:
		# swapping isn't allowed with shops
		DragManager.cancel_or_keep()
		DragManager.clear()
		return
	# do the swap
	if target_slot.accepts(item):
		# save old item
		var temp_item: ItemData = target_slot.item
		var temp_qty: int = target_slot.quantity
		# move drag item into slot
		inventory.set_slot(slot_index, quantity, item)
		# update buffs
		_process_item_buffs(item, quantity, from_inventory, temp_qty, true)
		# pick up the old item
		DragManager.start_drag(
				temp_item,
				temp_qty,
				inventory,
				slot_index,
				temp_item.icon
		)

func _process_transaction(
		quantity: int,
		item: ItemData = DragManager.item,
		from_inventory: Inventory = DragManager.from_inventory
) -> bool:
	var shop_inv: ShopInventory = from_inventory as ShopInventory
	var economy: EconomyComponent = _get_inventory_economy()
	# gets the custom cost override from the target slot
	var from_slot: InventorySlot = from_inventory.slots[DragManager.from_index]
	var custom_cost: int = from_slot.custom_cost if from_slot != null else -1

	var shop_economy: EconomyComponent = _get_inventory_economy(shop_inv)
	if(not shop_economy):
		shop_economy = shop_inv.shop_economy
	# if transaction fails, cancel drag
	if not shop_inv.purchase_item(item, quantity, economy, shop_economy, custom_cost):
		DragManager.cancel_or_keep()
		DragManager.clear()
		return false
	return true

func _process_sell(
		quantity: int,
		item: ItemData = DragManager.item,
		from_inventory: Inventory = DragManager.from_inventory
) -> bool:
	if from_inventory.inventory_component == null or from_inventory.inventory_component.owner_entity == null:
		return false

	var source_economy: EconomyComponent = _get_inventory_economy(from_inventory)
	if(not source_economy):
		source_economy = from_inventory.shop_economy

	var target_economy: EconomyComponent = _get_inventory_economy(inventory)
	if(not target_economy):
		target_economy = inventory.shop_economy

	if source_economy == null or target_economy == null: return false

	# gets the cost of the item, custom cost takes priority
	var from_slot: InventorySlot = from_inventory.slots[DragManager.from_index]
	var from_slot_cost: int = from_slot.custom_cost
	var cost: int = from_slot_cost if from_slot != null else -1
	if cost < 0:
		cost = item.base_cost * quantity
	
	if target_economy.can_afford(cost):
		target_economy.remove_coins(cost)
		source_economy.add_coins(cost)
	return false

func _get_inventory_economy(
		in_inv: Inventory = inventory
) -> EconomyComponent:
	if in_inv.inventory_component != null && in_inv.inventory_component.owner_entity != null:
		return in_inv.inventory_component.owner_entity.get_economy_component()
	return null

func _process_item_buffs(
		item: ItemData,
		quantity: int,
		from_inventory: Inventory,
		quantity_in_slot: int,
		swap: bool=false
) -> void:
	# if not moving from an inventory with component, ignore
	if from_inventory != null:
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
	if from_inventory != null:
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
	if inventory != null:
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
