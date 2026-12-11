class_name UIManager extends CanvasLayer

@export var hud_ui: HUD
@export var panel_ui: PanelUIManager
@export var inventory_window_scene: PackedScene
@export var shop_window_scene: PackedScene

var inventory_component: InventoryComponent
var economy_component: EconomyComponent

@onready var root: Control = $Root

func initialize(
		in_inventory_component: InventoryComponent,
		health_component: HealthComponent,
		stats_component: StatsComponent,
		in_economy_component: EconomyComponent
) -> void:
	inventory_component = in_inventory_component
	economy_component = in_economy_component

	hud_ui.set_health_component(health_component, stats_component)

	DragManager.ui_root = root

func open_inventory() -> UIWindow:
	return panel_ui.open_window(
			inventory_window_scene,
			PanelUIManager.Panel_Positions.LEFT,
			inventory_component
	)

func open_shop(
		shop_inventory: ShopInventory,
		economy: EconomyComponent=null,
		shop_economy: EconomyComponent=null
) -> ShopWindow:
	var buyer_economy: EconomyComponent = economy if economy else economy_component

	return panel_ui.open_shop_window(
			shop_window_scene,
			PanelUIManager.Panel_Positions.DEFAULT,
			shop_inventory,
			buyer_economy,
			shop_economy
	)

func close_window(
		window: UIWindow
) -> void:
	panel_ui.close_window_by_ref(window)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		open_inventory()

func get_ui_root() -> Control: return root