class_name ShopInteractable extends Interactable

@export var size: int = 0
@export var initial_items: Array[ItemData] = []
@export var item_quantities: Array[int] = []
@export var custom_prices: Array[int] = []

var shop_inventory: ShopInventory
var active_shop_window: ShopWindow = null
var interactor: Entity = null

func initialize(
		in_size: int,
		items: Array[ItemData],
		quantities: Array[int],
		prices: Array[int],
		interact_radius: float = 12
) -> void:
	size = in_size
	initial_items = items
	item_quantities = quantities
	custom_prices = prices
	$CollisionShape2D.shape.radius = interact_radius
	_setup_inventory()

func _ready() -> void:
	_setup_inventory()

func _setup_inventory() -> void:
	shop_inventory = ShopInventory.new(size, null)

	for i in range(min(size, initial_items.size())):
		var item: ItemData = initial_items[i]
		if item == null:
			continue
		var quantity: int = item_quantities[i] if i < item_quantities.size() else 1
		var custom_cost: int = custom_prices[i] if i < custom_prices.size() else -1
		shop_inventory.set_shop_slot(i, item, quantity, custom_cost)

func interact(entity: Entity) -> void:
	interactor = entity
	var economy: EconomyComponent = interactor.get_economy_component()

	if is_instance_valid(active_shop_window):
		close_shop()
		return

	active_shop_window = UiManager.open_shop(shop_inventory, economy)
	if active_shop_window:
		active_shop_window.on_closed.connect(_on_shop_window_closed)

func _on_shop_window_closed() -> void:
	active_shop_window = null
	interactor = null

func _process(_delta: float) -> void:
	if active_shop_window == null: return

	if not is_instance_valid(active_shop_window):
		active_shop_window = null
		interactor = null
		return

	if interactor != null:
		var max_distance_sqrd: float = interactor.get_stats_component().get_interaction_range() * interactor.get_stats_component().get_interaction_range() if interactor.get_stats_component() != null else 64.0 * 64.0
		if global_position.distance_squared_to(interactor.global_position) > max_distance_sqrd:
			close_shop()

func close_shop() -> void:
	if is_instance_valid(active_shop_window):
		var window_to_close: ShopWindow = active_shop_window
		active_shop_window = null
		interactor = null
		if window_to_close.on_closed.is_connected(_on_shop_window_closed):
			window_to_close.on_closed.disconnect(_on_shop_window_closed)
		UiManager.close_window(window_to_close)
	else:
		active_shop_window = null
		interactor = null
	
