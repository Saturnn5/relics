class_name ShopWindow extends UIWindow

@onready var button1: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/MoveButton1
@onready var button2: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/MoveButton2
@onready var close_button: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/CloseButton
@onready var title: Label = $PanelContainer/MarginContainer/VBoxContainer/Title
@onready var inventory_display: InventorySlotDisplay = $PanelContainer/MarginContainer/VBoxContainer/InventorySlotDisplay
@onready var shop_info: Label = $PanelContainer/MarginContainer/VBoxContainer/Footer/ShopInfo
@onready var shop_coins: Label = $PanelContainer/MarginContainer/VBoxContainer/Footer/ShopCoins

var shop_inventory: ShopInventory
var buyer_economy: EconomyComponent
var shop_economy: EconomyComponent

var is_open: bool = false

signal on_closed

func _ready() -> void:
	close_button.pressed.connect(close_window)

func initialize(
		in_panel_manager: PanelUIManager,
		in_col: PanelUIManager.Column,
		in_inv_comp: InventoryComponent=null
) -> void:
	move_button_1 = button1
	move_button_2 = button2
	super(in_panel_manager, in_col, in_inv_comp)

	# just in case, set the buyer economy to the inventory owner's economy
	if in_inv_comp != null and in_inv_comp.owner_entity != null:
		buyer_economy = in_inv_comp.owner_entity.get_economy_component()

func initialize_shop(
		in_shop_inventory: ShopInventory,
		in_economy: EconomyComponent,
		in_shop_economy: EconomyComponent
) -> void:
	if in_economy != buyer_economy:
		buyer_economy = in_economy

	shop_economy = in_shop_economy

	set_shop_inventory(in_shop_inventory)

func _update_shop_display() -> void:
	if shop_inventory:
		inventory_display.set_inventory(shop_inventory)
	
	if shop_economy:
		shop_coins.text = "Coins: %d" % shop_economy.get_coins()
	
func close_window() -> void:
	if panel_manager:
		panel_manager.close_window_by_ref(self)

func set_title(new_title: String) -> void:
	title.text = new_title

func on_window_opened() -> void:
	is_open = true
	_connect_signals()
	_update_shop_display()

func on_window_closed() -> void:
	is_open = false
	_disconnect_signals()
	on_closed.emit()

func set_shop_inventory(
		in_shop_inventory: ShopInventory,
		shop_title: String = "Shop Inventory"
) -> void:
	if shop_inventory != in_shop_inventory:
		_disconnect_inventory_signals()
		shop_inventory = in_shop_inventory

		if is_open:
			_connect_inventory_signals()

	set_title(shop_title)
	_update_shop_display()

func _on_coins_changed(new_amount: int, change: int) -> void:
	var change_sign: String = "+" if change > 0 else ""
	shop_coins.text = "Coins: %d (%s%d)" % [new_amount, change_sign, change]

func _on_item_purchased(item: ItemData, quantity: int, total_cost: int) -> void:
	var item_name: String = item.display_name if item else "Item"
	var coins: int = buyer_economy.get_coins() if buyer_economy else 0
	shop_info.text = "Bought %dx %s for %d coins | Coins: %d" % [quantity, item_name, total_cost, coins]

func _on_purchase_failed(item: ItemData, _quantity: int, total_cost: int, reason: String) -> void:
	var item_name: String = item.display_name if item else "Item"
	shop_info.text = "Cannot buy %s (%d coins): %s" % [item_name, total_cost, reason]

func _connect_signals() -> void:
	_connect_inventory_signals()

	if shop_economy:
		if not shop_economy.coins_changed.is_connected(_on_coins_changed):
			shop_economy.coins_changed.connect(_on_coins_changed)

func _disconnect_signals() -> void:
	_disconnect_inventory_signals()

	if shop_economy:
		if shop_economy.coins_changed.is_connected(_on_coins_changed):
			shop_economy.coins_changed.disconnect(_on_coins_changed)

func _connect_inventory_signals() -> void:
	if shop_inventory == null:
		return

	if not shop_inventory.item_purchased.is_connected(_on_item_purchased):
		shop_inventory.item_purchased.connect(_on_item_purchased)

	if not shop_inventory.purchase_failed.is_connected(_on_purchase_failed):
		shop_inventory.purchase_failed.connect(_on_purchase_failed)


func _disconnect_inventory_signals() -> void:
	if shop_inventory == null:
		return

	if shop_inventory.item_purchased.is_connected(_on_item_purchased):
		shop_inventory.item_purchased.disconnect(_on_item_purchased)

	if shop_inventory.purchase_failed.is_connected(_on_purchase_failed):
		shop_inventory.purchase_failed.disconnect(_on_purchase_failed)
