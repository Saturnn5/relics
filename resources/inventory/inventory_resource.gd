class_name InventoryResource extends Resource

enum InventoryType {
	MAIN,
	EQUIPMENT,
	RUNE,
	BAG_OF_HOLDING
}

@export var inventory_type: InventoryType
# size is used when there should be more slots than items
# size should be calc'd as max(size, items.size())
@export var size: int
@export var items: Array[ItemData]