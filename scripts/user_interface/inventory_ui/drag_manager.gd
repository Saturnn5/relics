extends Node

var item: ItemData
var quantity: int
var from_inventory: Inventory
var from_index: int

var icon: TextureRect
var active: bool = false

var ui_root: Control

var input_layer: InputLayerEntry

func start_drag(
		p_item: ItemData,
		p_quantity: int,
		inv: Inventory,
		index: int,
		texture: Texture2D,
) -> void:
	item = p_item
	quantity = p_quantity
	from_inventory = inv
	from_index = index
	active = true

	if icon != null:
		icon.queue_free()
	icon = TextureRect.new()
	icon.texture = texture
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.size = Vector2(24, 24)

	ui_root.add_child(icon)

	input_layer = add_input_layer()

func add_input_layer() -> InputLayerEntry:
	var entry: InputLayerEntry = InputManager.push_layer(self)

	entry.allowed_groups = [
		InputManager.InputGroup.MOVEMENT,
		InputManager.InputGroup.UI,
		]

	entry.consumed_groups = [
		InputManager.InputGroup.COMBAT,
		InputManager.InputGroup.INTERACTION
	]
	
	return entry

func clear() -> void:
	active = false
	item = null
	quantity = 0
	from_inventory = null
	from_index = -1

	if icon:
		icon.queue_free()
		icon = null

	InputManager.remove_layer(input_layer)
	input_layer = null

func _process(_delta: float) -> void:
	if active and icon:
		icon.global_position = get_viewport().get_mouse_position()

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		finish_drop()

func finish_drop() -> void:
	var world_mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var ui_hover: Control = get_viewport().gui_get_hovered_control()

	if ui_hover == null:
		if !drop_to_world(world_mouse_pos):
			cancel_or_keep()
	else:
		cancel_or_keep()

	clear()

func drop_to_world(pos: Vector2) -> bool:
	if from_inventory == null: return false
	# if the player tries to drop an item from a shop inventory, reject
	if from_inventory is ShopInventory: return false
	
	# if there is no inventory component, reject
	if from_inventory.inventory_component == null: return false
	# make inventory component spawn item pickup
	from_inventory.inventory_component.spawn_item_pickup(item, quantity, pos)
	return true

func cancel_or_keep() -> void:
	if from_inventory == null:
		return

	var slot: InventorySlot = from_inventory.slots[from_index]

	# If original slot is empty, restore it
	if slot == null or slot.is_empty():
		from_inventory.set_slot(from_index, quantity, item)
		return

	# If same item exists, try to merge back
	if slot.item.id == item.id:
		var total: int = slot.quantity + quantity
		var max_stack: int = item.max_stack

		if total <= max_stack:
			from_inventory.set_slot(from_index, total, item)
		else:
			# when there is leftover, fill the slot
			from_inventory.set_slot(from_index, max_stack, item)

			var leftover: int = total - max_stack
			# try to add leftover to the inventory
			# if it doesn't fit, cancel
			var extra: int = from_inventory.add_item(item, leftover)
			if extra > 0:
				drop_to_world(get_viewport().get_mouse_position())
	else:
		var extra: int = from_inventory.add_item(item, quantity)
		if extra > 0:
			drop_to_world(get_viewport().get_mouse_position())

	from_inventory.inventory_changed.emit()

func remove_from_drag(
		in_q: int
) -> void:
	if ! active:
		return

	quantity -= in_q

	if quantity <= 0:
		clear()
