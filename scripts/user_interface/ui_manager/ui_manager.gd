class_name UIManager extends CanvasLayer

@export var inventory_window_scene: PackedScene
@export var shop_window_scene: PackedScene
@export var dialogue_window_scene: PackedScene
@export var interaction_menu_scene: PackedScene

var inventory_component: InventoryComponent
var economy_component: EconomyComponent

var active_interaction_menu: InteractionMenu = null
var interaction_menu_input_layer: InputLayerEntry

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

func open_inventory_panel() -> UIWindow:
	return panel_ui.open_window(
			inventory_window_scene,
			PanelUIManager.PanelPosition.LEFT,
			inventory_component
	)

func open_shop_panel(
		shop_inventory: ShopInventory,
		economy: EconomyComponent=null,
		shop_economy: EconomyComponent=null
) -> ShopWindow:
	var buyer_economy: EconomyComponent = economy if economy else economy_component

	return panel_ui.open_shop_window(
			shop_window_scene,
			PanelUIManager.PanelPosition.DEFAULT,
			shop_inventory,
			buyer_economy,
			shop_economy
	)

func open_dialogue_panel(
		dialogue_component: DialogueComponent
) -> DialogueWindow:
	print("opening dialogue panel")
	return panel_ui.open_dialogue_window(
			dialogue_window_scene,
			PanelUIManager.PanelPosition.DEFAULT,
			dialogue_component
	)

func close_window(
		window: UIWindow
) -> void:
	panel_ui.close_window_by_ref(window)

func add_interaction_menu_input_layer() -> InputLayerEntry:
	var entry: InputLayerEntry = InputManager.push_layer(self)

	entry.allowed_groups = [
		InputManager.InputGroup.MOVEMENT,
		InputManager.InputGroup.UI
	]

	entry.consumed_groups = [
		InputManager.InputGroup.COMBAT,
		InputManager.InputGroup.INTERACTION
	]
	
	return entry

func open_interaction_menu(
		interactions: Array[Interaction],
		position: Vector2
) -> InteractionMenu:
	var menu: InteractionMenu = interaction_menu_scene.instantiate() as InteractionMenu
	if menu == null: return null

	get_ui_root().add_child(menu)
	
	await menu.initialize(interactions)
	
	var screen_position: Vector2 = get_viewport().get_canvas_transform() * position
	menu.global_position = screen_position - menu.size / 2.0
	
	
	active_interaction_menu = menu
	interaction_menu_input_layer = add_interaction_menu_input_layer()
	
	return menu

func close_interaction_menu() -> void:
	if active_interaction_menu != null:	
		active_interaction_menu.queue_free()
		active_interaction_menu = null
	
	InputManager.remove_layer(interaction_menu_input_layer)
	if interaction_menu_input_layer != null: interaction_menu_input_layer = null

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		open_inventory_panel()

func get_ui_root() -> Control: return root

# returns true if an interactive ui element is present
# used by panel manager to block opening panels on top of interactive ui
func is_interactive_ui_present() -> bool:
	return is_instance_valid(active_interaction_menu)
