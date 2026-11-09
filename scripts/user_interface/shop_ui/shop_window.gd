class_name ShopWindow extends UIWindow

@onready var close_button : Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/CloseButton
@onready var title : Label = $PanelContainer/MarginContainer/VBoxContainer/Title
@onready var inventory_display : InventorySlotDisplay = $PanelContainer/MarginContainer/VBoxContainer/InventorySlotDisplay
@onready var shop_info: Label = $PanelContainer/MarginContainer/VBoxContainer/Footer/ShopInfo

var shop_inventory: ShopInventory
var economy : EconomyComponent

func initialize(
		panel_manager : PanelUIManager,
		in_inv_comp : InventoryComponent = null,
		in_shop_inventory : ShopInventory = null,
		in_economy : EconomyComponent = null
) -> void:
	close_button.pressed.connect(panel_manager.close_window_by_ref.bind(self))

	if in_economy != null:
		economy = in_economy
	elif in_inv_comp and in_inv_comp.owner_entity:
		economy = in_inv_comp.owner_entity.get_economy_component()
	
	if economy:
		economy.coins_changed.connect(_on_coins_changed)
	
	if in_shop_inventory:
		set_shop_inventory(in_shop_inventory)
	

func on_window_opened() -> void:
	pass

func on_window_closed() -> void:
	if shop_inventory:
		if shop_inventory.item_purchased.is_connected(_on_item_purchased):
			shop_inventory.item_purchased.disconnect(_on_item_purchased)
		if shop_inventory.purchase_failed.is_connected(_on_purchase_failed):
			shop_inventory.purchase_failed.disconnect(_on_purchase_failed)

func set_shop_inventory(
		in_shop_inventory : ShopInventory,
		shop_title : String = "Shop Inventory"
) -> void:
	if shop_inventory:
		if shop_inventory.item_purchased.is_connected(_on_item_purchased):
			shop_inventory.item_purchased.disconnect(_on_item_purchased)
		if shop_inventory.purchase_failed.is_connected(_on_purchase_failed):
			shop_inventory.purchase_failed.disconnect(_on_purchase_failed)
	
	shop_inventory = in_shop_inventory
	title.text = shop_title
	
	if shop_inventory:
		shop_inventory.item_purchased.connect(_on_item_purchased)
		shop_inventory.purchase_failed.connect(_on_purchase_failed)
		inventory_display.set_inventory(shop_inventory)

func _on_coins_changed(_new_amount : int, _change : int) -> void:
	print("Coins changed: %d" % _new_amount)

func _on_item_purchased(item : ItemData, quantity : int, total_cost : int) -> void:
	var item_name : String = item.display_name if item else "Item"
	var coins : int = economy.get_coins() if economy else 0
	shop_info.text = "Bought %dx %s for %d coins | Coins: %d" % [quantity, item_name, total_cost, coins]

func _on_purchase_failed(item : ItemData, _quantity : int, total_cost : int, reason : String) -> void:
	var item_name : String = item.name if item else "Item"
	shop_info.text = "Cannot buy %s (%d coins): %s" % [item_name, total_cost, reason]
