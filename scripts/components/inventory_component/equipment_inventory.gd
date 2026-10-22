class_name EquipmentInventory extends Inventory

func _init(
	size : int,
	parent : InventoryComponent = null
) -> void:
	# minimum size = 5
	if size < 5:
		size = 5
	super(size, parent)

	slots[0] = InventorySlot.new(InventorySlot.SlotType.WEAPON)
	slots[1] = InventorySlot.new(InventorySlot.SlotType.HELMET)
	slots[2] = InventorySlot.new(InventorySlot.SlotType.ARMOR)
	slots[3] = InventorySlot.new(InventorySlot.SlotType.BOOTS)

	for i in range(4, size):
		slots[i] = InventorySlot.new(InventorySlot.SlotType.ARTIFACT)