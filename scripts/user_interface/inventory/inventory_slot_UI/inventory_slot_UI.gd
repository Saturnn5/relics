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
