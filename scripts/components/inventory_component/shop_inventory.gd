class_name ShopInventory extends Inventory

signal item_purchased(item : ItemData, quantity : int, total_cost : int)
signal purchase_failed(item : ItemData, quantity : int, total_cost : int, reason : String)

var infinite_stock : bool = false

func _init(
	size : int,
	parent : InventoryComponent = null,
	p_infinite_stock : bool = false
) -> void:
	super(size, parent)
	infinite_stock = p_infinite_stock

func set_shop_slot(
	index : int,
	p_item : ItemData,
	p_quantity : int = 1,
	p_custom_cost : int = -1
) -> void:
	if index < 0 or index >= slots.size():
		return
	var slot := slots[index]
	slot.item = p_item
	slot.quantity = p_quantity
	slot.custom_cost = p_custom_cost
	inventory_changed.emit()

func get_slot_cost(index : int) -> int:
	if index < 0 or index >= slots.size():
		return 0
	return slots[index].get_cost()

func get_total_cost(index : int, quantity : int) -> int:
	return get_slot_cost(index) * quantity

func can_purchase(
	index : int,
	quantity : int,
	economy : EconomyComponent
) -> bool:
	if index < 0 or index >= slots.size():
		return false
	
	var slot : InventorySlot = slots[index]
	
	if slot.is_empty() or slot.quantity < quantity || economy == null:
		return false

	var total_cost : int = get_total_cost(index, quantity)
	return economy.can_afford(total_cost)

func purchase_dragged_item(
		item : ItemData,
		quantity : int,
		economy : EconomyComponent,
		custom_cost : int = -1
) -> bool:
	if item == null or economy == null:
		return false

	var unit_cost := custom_cost if custom_cost >= 0 else item.base_cost
	var total_cost := unit_cost * quantity

	if not economy.transaction(total_cost):
		purchase_failed.emit(item, quantity, total_cost, "Insufficient funds")
		return false

	item_purchased.emit(item, quantity, total_cost)
	return true