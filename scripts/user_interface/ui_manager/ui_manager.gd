class_name UIManager extends CanvasLayer

@export var inventory_window_scene: PackedScene
@export var shop_window_scene: PackedScene
@export var interaction_menu_scene: PackedScene

var inventory_component: InventoryComponent
var economy_component: EconomyComponent

var input_entry: InputLayerEntry

@onready var root: Control = $Root
@onready var hud_ui: HUD = $Root/Hud
@onready var panel_ui: PanelUIManager = $Root/PanelUIManager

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

func make_interaction_menu(
		interactions: Array[Interaction],
		position: Vector2
) -> InteractionMenu:
	var menu: InteractionMenu = interaction_menu_scene.instantiate() as InteractionMenu
	if menu == null: return null

	get_ui_root().add_child(menu)
	
	await menu.initialize(interactions)
	
	var screen_position: Vector2 = get_viewport().get_canvas_transform() * position
	menu.global_position = screen_position - menu.size / 2.0
	
	return menu

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		open_inventory()

func get_ui_root() -> Control: return root