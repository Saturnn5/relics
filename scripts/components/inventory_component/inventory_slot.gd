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
var quantity : int = 0
var custom_cost : int = -1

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

	if slot_type == SlotType.RUNE:
		return p_item.has_tag(ItemData.TAG_RUNE)

	if p_item.equipment_data == null:
		return false
	
	return p_item.equipment_data.equipment_type == slot_type

func is_empty() -> bool:
	return item == null

func get_cost() -> int:
	if custom_cost >= 0:
		return custom_cost
	if item != null:
		return item.base_cost
	return 0
	