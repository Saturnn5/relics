class_name UIManager extends CanvasLayer

@export var inventory_ui : InventoryUI
@export var hud_ui : HUD

var inventory_component : InventoryComponent

@onready var root : Control = $UIRoot

func initialize(
	in_inventory_component : InventoryComponent,
	health_component : HealthComponent,
	stats_component : StatsComponent
) -> void:
	inventory_component = in_inventory_component
	
	inventory_ui.set_inventory(
		inventory_component.main_inventory
	)
	
	hud_ui.set_health_component(health_component, stats_component)
		
	DragManager.ui_root = root

func toggle_inventory() -> void:
	if inventory_ui.visible:
		close_inventory()
	else:
		open_inventory()

func open_inventory() -> void:
	inventory_ui.show()

func close_inventory() -> void:
	inventory_ui.hide()

func show_main_inventory() -> void:
	inventory_ui.set_inventory(
		inventory_component.main_inventory
	)

func show_rune_inventory() -> void:
	inventory_ui.set_inventory(
		inventory_component.rune_inventory
	)

func show_equipment_inventory() -> void:
	inventory_ui.set_inventory(
		inventory_component.equipment_inventory
	)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if !inventory_ui.visible:
			toggle_inventory()
			show_main_inventory()
		elif inventory_ui.inventory == inventory_component.equipment_inventory:
			toggle_inventory()
		elif inventory_ui.inventory == inventory_component.main_inventory:
			show_rune_inventory()
		elif inventory_ui.inventory == inventory_component.rune_inventory:
			show_equipment_inventory()
		
