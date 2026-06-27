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
				drop_item()
			else:
				begin_drag()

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
	
	inventory.empty_slot(slot_index)

func drop_item() -> void:
	var target_slot: InventorySlot = inventory.slots[slot_index]
	
	# put into empty slot
	if target_slot == null or target_slot.is_empty():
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
			inventory.add_item(DragManager.item, leftover)
		
		DragManager.clear()
		return
	
	# swap
	var temp_item: ItemData = target_slot.item
	var temp_qty : int = target_slot.quantity
	
	inventory.set_slot(slot_index, DragManager.quantity, DragManager.item)
	
	DragManager.item = temp_item
	DragManager.quantity = temp_qty
	DragManager.from_index = slot_index