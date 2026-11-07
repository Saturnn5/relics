class_name InventoryWindow extends UIWindow

enum InventoryType {
	MAIN,
	EQUIPMENT,
	RUNE
}

@onready var inventory_display : InventorySlotDisplay = $PanelContainer/MarginContainer/VBoxContainer/InventorySlotDisplay

@onready var main_button : Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/LeftHeader/MainButton
@onready var equip_button : Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/LeftHeader/EquipmentButton
@onready var rune_button : Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/LeftHeader/RuneButton
@onready var close_button : Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/RightHeader/CloseButton
@onready var title : Label = $PanelContainer/MarginContainer/VBoxContainer/Title

var inventory_component : InventoryComponent

var current_inventory : InventoryType = InventoryType.MAIN
	
func initialize(
	in_inv_comp : InventoryComponent
) -> void:
	inventory_component = in_inv_comp
		
	main_button.pressed.connect(switch_inventory.bind(InventoryType.MAIN))
	equip_button.pressed.connect(switch_inventory.bind(InventoryType.EQUIPMENT))
	rune_button.pressed.connect(switch_inventory.bind(InventoryType.RUNE))
	
	switch_inventory(InventoryType.MAIN)
	print(main_button.global_position)
	print(equip_button.global_position)
	print(rune_button.global_position)
	
func on_window_opened() -> void:
	print("inventory opened!")

func on_window_closed() -> void:
	print("inventory closed!")

func switch_inventory(type : InventoryType) -> void:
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
	
	refresh_inventory()

func refresh_inventory() -> void:
	pass
