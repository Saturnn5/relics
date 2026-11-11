class_name InventoryWindow extends UIWindow

enum InventoryType {
	MAIN,
	EQUIPMENT,
	RUNE
}

@onready var inventory_display: InventorySlotDisplay = $PanelContainer/MarginContainer/VBoxContainer/InventorySlotDisplay

@onready var main_button: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/LeftHeader/MainButton
@onready var equip_button: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/LeftHeader/EquipmentButton
@onready var rune_button: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/LeftHeader/RuneButton
@onready var button1: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/RightHeader/MoveButton1
@onready var button2: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/RightHeader/MoveButton2
@onready var close_button: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/RightHeader/CloseButton
@onready var title: Label = $PanelContainer/MarginContainer/VBoxContainer/Title
@onready var info: Label = $PanelContainer/MarginContainer/VBoxContainer/Footer/InventoryInfo

var inventory_component: InventoryComponent
var economy_component: EconomyComponent

var current_inventory: InventoryType = InventoryType.MAIN

func initialize(
		in_panel_manager: PanelUIManager,
		in_col: PanelUIManager.Column,
		in_inv_comp: InventoryComponent
) -> void:
	move_button_1 = button1
	move_button_2 = button2
	super(in_panel_manager, in_col, in_inv_comp)
	
	inventory_component = in_inv_comp
	if inventory_component != null and inventory_component.owner_entity != null:
		economy_component = inventory_component.owner_entity.get_economy_component()
		if economy_component != null:
			economy_component.coins_changed.connect(_on_coins_changed.bind())

	main_button.pressed.connect(switch_inventory.bind(InventoryType.MAIN))
	equip_button.pressed.connect(switch_inventory.bind(InventoryType.EQUIPMENT))
	rune_button.pressed.connect(switch_inventory.bind(InventoryType.RUNE))
	close_button.pressed.connect(in_panel_manager.close_window_by_ref.bind(self))

	switch_inventory(InventoryType.MAIN)

func on_window_opened() -> void:
	pass

func on_window_closed() -> void:
	pass

func switch_inventory(type: InventoryType) -> void:
	current_inventory = type

	match type:
		InventoryType.MAIN:
			inventory_display.set_inventory(inventory_component.main_inventory)
			title.text = "Main Inventory"
		InventoryType.EQUIPMENT:
			inventory_display.set_inventory(inventory_component.equipment_inventory)
			title.text = "Equipment Inventory"
		InventoryType.RUNE:
			inventory_display.set_inventory(inventory_component.rune_inventory)
			title.text = "Rune Inventory"

	if economy_component != null:
		info.text = ("Coins: %d" % economy_component.get_coins())

func _on_coins_changed(new_value: int, change: int) -> void:
	if economy_component != null:
		info.text = "Coins: %d" % new_value
		if change > 0:
			info.text = info.text + " (+%d)" % change
		else:
			info.text = info.text + " (%d)" % change
