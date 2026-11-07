class_name UIManager extends CanvasLayer

@export var hud_ui : HUD
@export var panel_ui : PanelUIManager
@export var inventory_window_scene : PackedScene

var inventory_component : InventoryComponent

@onready var root : Control = $Root

func initialize(
	in_inventory_component : InventoryComponent,
	health_component : HealthComponent,
	stats_component : StatsComponent
) -> void:
	inventory_component = in_inventory_component
	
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

func close_inventory() -> void:
	panel_ui.close_window_by_col(PanelUIManager.Column.LEFT)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		open_inventory()
#		if !inventory_ui.visible:
#			toggle_inventory()
#			show_main_inventory()
#		elif inventory_ui.inventory == inventory_component.equipment_inventory:
#			toggle_inventory()
#		elif inventory_ui.inventory == inventory_component.main_inventory:
#			show_rune_inventory()
#		elif inventory_ui.inventory == inventory_component.rune_inventory:
#			show_equipment_inventory()
