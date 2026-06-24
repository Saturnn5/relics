class_name EquipmentData extends Resource

var equipment_type : InventorySlot.SlotType

func _init(
	type : InventorySlot.SlotType
) -> void:
	equipment_type = type