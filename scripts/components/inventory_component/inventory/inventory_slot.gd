class_name InventorySlot extends RefCounted

enum SlotType {
	GENERIC,
	RUNE,
	WEAPON,
	HELMET,
	ARMOR,
	BOOTS,
	ARTIFACT
}

var slot_type : SlotType
var item : ItemData
var quantity : int = 1

func _init(
	p_slot_type : SlotType,
	p_item : ItemData = null,
	p_quantity : int = 0
) -> void:
	slot_type = p_slot_type
	item = p_item
	quantity = p_quantity

func accepts(
	p_item : ItemData
) -> bool:
	if slot_type == SlotType.GENERIC:
		return true
	
	if item.equipment_data == null:
		return false
	
	return p_item.slot == slot_type

func is_empty() -> bool:
	return item == null
	