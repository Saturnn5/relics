class_name InventorySlotUI extends Control

var inventory : Inventory
var slot_index : int

@onready var bg : Panel = $Background
@onready var icon : TextureRect = $Background/Icon
@onready var count_label : Label = $Background/Count

func initialize(
	p_inventory : Inventory,
	index : int
) -> void:
	inventory = p_inventory
	slot_index = index
	
	refresh() 

func refresh() -> void:
	var slot : InventorySlot = inventory.slots[slot_index]
		
	if slot.is_empty():
		icon.texture = null
		count_label.text = ""
		return
	
	icon.texture = slot.item.icon
	
	if slot.item.max_stack > 1:
		count_label.text = str(slot.quantity)
	else:
		count_label.text = ""

func _gui_input(event : InputEvent) -> void:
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
	# used for removing items from slot immediately when drag begins
	inventory.set_slot(
		slot_index,
		slot.quantity - amount_to_move,
		slot.item
	)

func accept_item() -> void:
	var target_slot: InventorySlot = inventory.slots[slot_index]
	
	# check for transaction
	if DragManager.from_inventory is ShopInventory and inventory is not ShopInventory:
		var shop_inv : ShopInventory = DragManager.from_inventory as ShopInventory
		var buyer_economy : EconomyComponent
		if inventory.inventory_component != null && inventory.inventory_component.owner_entity != null:
			buyer_economy = inventory.inventory_component.owner_entity.get_economy_component()
		# check whether the transaction is possible
		if !shop_inv.purchase_dragged_item(DragManager.item, DragManager.quantity, buyer_economy):
			DragManager.cancel_or_keep()
			DragManager.clear()
			return
	
	# put into empty slot
	if target_slot == null or target_slot.is_empty():
		if target_slot.accepts(DragManager.item):
			inventory.set_slot(slot_index, DragManager.quantity, DragManager.item)		
			DragManager.clear()
		return
	
	# stack together
	if target_slot.item.id == DragManager.item.id:
		var total : int = target_slot.quantity + DragManager.quantity
		
		inventory.set_slot(
			slot_index,
			min(total, target_slot.item.max_stack),
			target_slot.item
		)
		
		var leftover: int = total - target_slot.item.max_stack
		if leftover > 0:
			DragManager.from_inventory.set_slot(
				DragManager.from_index,
				leftover,
				DragManager.item
			)
		
		DragManager.clear()
		return
	
	# cannot swap with shops
	if DragManager.from_inventory is ShopInventory:
		DragManager.cancel_or_keep()
		DragManager.clear()
		return
	# do the swap
	var temp_item: ItemData = target_slot.item
	var temp_qty : int = target_slot.quantity
	
	inventory.set_slot(slot_index, DragManager.quantity, DragManager.item)
	
	DragManager.item = temp_item
	DragManager.quantity = temp_qty
	DragManager.from_index = slot_index

func drop_one_item() -> void:
	var target_slot: InventorySlot = inventory.slots[slot_index]

	# check for transaction
	if DragManager.from_inventory is ShopInventory and inventory is not ShopInventory:
		var shop_inv : ShopInventory = DragManager.from_inventory as ShopInventory
		var buyer_economy : EconomyComponent
		if inventory.inventory_component != null && inventory.inventory_component.owner_entity != null:
			buyer_economy = inventory.inventory_component.owner_entity.get_economy_component()
		# check whether the transaction is possible
		if !shop_inv.purchase_dragged_item(DragManager.item, 1, buyer_economy):
			DragManager.cancel_or_keep()
			DragManager.clear()
			return
	
	# put into empty slot
	if target_slot == null or target_slot.is_empty():
		inventory.set_slot(slot_index, 1, DragManager.item)
		DragManager.remove_one_from_drag()
		return
	
	# stack together
	if target_slot.item.id == DragManager.item.id:
		var total : int = target_slot.quantity + 1
		
		inventory.set_slot(
			slot_index,
			min(total, target_slot.item.max_stack),
			target_slot.item
		)
		
		var leftover: int = total - target_slot.item.max_stack
		if leftover > 0:
			inventory.add_item(DragManager.item, leftover)
		
		DragManager.remove_one_from_drag()
		return
