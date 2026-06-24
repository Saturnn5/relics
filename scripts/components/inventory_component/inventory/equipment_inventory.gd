class_name EquipmentInventory extends Inventory

func _init() -> void:
	super(7)

	slots[0] = InventorySlot.new(InventorySlot.SlotType.WEAPON)
	slots[1] = InventorySlot.new(InventorySlot.SlotType.HELMET)
	slots[2] = InventorySlot.new(InventorySlot.SlotType.ARMOR)
	slots[3] = InventorySlot.new(InventorySlot.SlotType.BOOTS)

	slots[4] = InventorySlot.new(InventorySlot.SlotType.ARTIFACT)
	slots[5] = InventorySlot.new(InventorySlot.SlotType.ARTIFACT)
	slots[6] = InventorySlot.new(InventorySlot.SlotType.ARTIFACT)