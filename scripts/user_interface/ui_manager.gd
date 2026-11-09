class_name UIManager extends CanvasLayer

@export var hud_ui : HUD
@export var panel_ui : PanelUIManager
@export var inventory_window_scene : PackedScene
@export var shop_window_scene : PackedScene

var inventory_component : InventoryComponent
var economy_component : EconomyComponent

@onready var root : Control = $Root

func initialize(
	in_inventory_component : InventoryComponent,
	health_component : HealthComponent,
	stats_component : StatsComponent,
	in_economy_component : EconomyComponent
) -> void:
	inventory_component = in_inventory_component
	in_economy_component = in_economy_component	
	
	hud_ui.set_health_component(health_component, stats_component)
			
	DragManager.ui_root = root

func toggle_inventory() -> void:
	if panel_ui.visible:
		close_inventory()
	else:
		open_inventory()

func open_inventory() -> void:
	panel_ui.open_window(
			inventory_window_scene,
			PanelUIManager.Panel_Positions.DEFAULT,
			inventory_component
	)

func open_shop() -> void:
	var shop_inventory : ShopInventory = ShopInventory.new(1)
	var item : ItemData = preload("res://data/items/scrap/scrap_basic.tres")
	
	shop_inventory.set_shop_slot(0, item, 1, 5)
	
	panel_ui.open_shop_window(
		shop_window_scene,
		PanelUIManager.Panel_Positions.DEFAULT,
		shop_inventory,
		economy_component
	)

func close_inventory() -> void:
	panel_ui.close_window_by_col(PanelUIManager.Column.LEFT)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		open_inventory()
	if event.is_action_pressed("debug action"):
		open_shop()
		
#		if !inventory_ui.visible:
#			toggle_inventory()
#			show_main_inventory()
#		elif inventory_ui.inventory == inventory_component.equipment_inventory:
#			toggle_inventory()
#		elif inventory_ui.inventory == inventory_component.main_inventory:
#			show_rune_inventory()
#		elif inventory_ui.inventory == inventory_component.rune_inventory:
#			show_equipment_inventory()
