class_name InventoryComponent extends EntityComponent

var main_inventory: MainInventory
var rune_inventory: RuneInventory
var equipment_inventory: EquipmentInventory

# stat buff ids for all items from each inventory
var equipment_buff_ids: Dictionary
var relic_buff_ids: Dictionary
var rune_buff_ids: Dictionary

var inventory_size: float
var equipment_size: float
var rune_size: float

var stats_component: StatsComponent

func _init(p_owner: Entity) -> void:
	super(p_owner)
	stats_component = owner_entity.get_stats_component()
	stats_component.on_stats_changed.connect(_on_stats_refreshed)
	
	main_inventory = MainInventory.new(0, self)
	rune_inventory = RuneInventory.new(0, self)
	equipment_inventory = EquipmentInventory.new(0, self)
	
	equipment_buff_ids = {}
	relic_buff_ids = {}
	rune_buff_ids = {}

# returns true if the entire item stack was added
func add_item(
		item: ItemData,
		quantity: int
) -> int:
	var leftover: int = main_inventory.add_item(item, quantity)
	# if only some was added, apply buffs for them
	# if not, apply buffs for the whole stack
	if leftover != 0:
		apply_item_buffs(item, quantity - leftover, main_inventory)
	else:
		apply_item_buffs(item, quantity, main_inventory)
	return leftover

func drop_item_to_world(
		item: ItemData,
		quantity: int,
		world_position: Vector2
) -> bool:
	var result: bool

	if main_inventory.find_item(item.id) != -1:
		if main_inventory.remove_item(item, quantity):
			result = true
	elif equipment_inventory.find_item(item.id) != -1:
		if equipment_inventory.remove_item(item, quantity):
			result = true
	else:
		result = rune_inventory.remove_item(item, quantity)

	if result:
		if world_position == null:
			world_position = owner_entity.get_global_position()
		
		world_position = cap_drop_range(world_position)
				
		spawn_item_pickup(item, quantity, world_position)
		return true
	return false
# used by drag manager to drop a held item
func spawn_item_pickup(
		item: ItemData,
		quantity: int,
		world_position: Vector2
) -> void:
	var drop: ItemPickup = ItemPickup.new(
			item,
			quantity,
			cap_drop_range(world_position)
	)

	owner_entity.get_tree().current_scene.add_child(drop.get_interaction_area())
	
	drop.initialize(item, quantity)

	remove_item_buffs(item, quantity, DragManager.from_inventory)

func cap_drop_range(
		world_position: Vector2
) -> Vector2:
	if stats_component != null:
		var max_range: float = stats_component.get_interaction_range()
		var entity_pos: Vector2 = owner_entity.get_global_position()
		var distance: float = entity_pos.distance_to(world_position)
		if distance > max_range:
			return entity_pos + (world_position - entity_pos).normalized() * max_range
	return world_position

func get_item_count() -> int:
	return main_inventory.num_items + rune_inventory.num_items + equipment_inventory.num_items

func has_item(
		item: ItemData
) -> bool:
	return (
			main_inventory.find_item(item.id) != -1
			or rune_inventory.find_item(item.id) != -1
			or equipment_inventory.find_item(item.id) != -1
	)

func apply_item_buffs(
		item: ItemData,
		quantity: int,
		inventory: Inventory
) -> void:
	apply_item_relic_buffs(item, quantity)
	apply_item_equipment_buffs(item, quantity, inventory)
	apply_item_rune_buffs(item, quantity, inventory)

func apply_item_relic_buffs(
		item: ItemData,
		quantity: int
) -> void:
	if item.relic_data != null:
		apply_modifiers(item, quantity, item.relic_data.on_pickup_stat_modifiers, relic_buff_ids)

func apply_item_equipment_buffs(
		item: ItemData,
		quantity: int,
		inventory: Inventory
) -> void:
	if item.equipment_data != null and inventory is EquipmentInventory:
		apply_modifiers(item, quantity, item.equipment_data.on_equip_stat_modifiers, equipment_buff_ids)

func apply_item_rune_buffs(
		item: ItemData,
		quantity: int,
		inventory: Inventory
) -> void:
	if item.rune_data != null and inventory is RuneInventory:
		apply_modifiers(item, quantity, item.rune_data.on_equip_stat_modifiers, rune_buff_ids)

func remove_item_buffs(
		item: ItemData,
		quantity: int,
		inventory: Inventory
) -> void:
	remove_item_relic_buffs(item, quantity)
	remove_item_equipment_buffs(item, quantity, inventory)
	remove_item_rune_buffs(item, quantity, inventory)

func remove_item_relic_buffs(
		item: ItemData,
		quantity: int,
) -> void:
	if item.relic_data != null:
		remove_modifiers(item, quantity, item.relic_data.on_pickup_stat_modifiers, relic_buff_ids)

func remove_item_equipment_buffs(
		item: ItemData,
		quantity: int,
		inventory: Inventory
) -> void:
	if item.equipment_data != null and inventory is EquipmentInventory:
		remove_modifiers(item, quantity, item.equipment_data.on_equip_stat_modifiers, equipment_buff_ids)

func remove_item_rune_buffs(
		item: ItemData,
		quantity: int,
		inventory: Inventory
) -> void:
	if item.rune_data != null and inventory is RuneInventory:
		remove_modifiers(item, quantity, item.rune_data.on_equip_stat_modifiers, rune_buff_ids)

func apply_modifiers(
		item: ItemData,
		quantity: int,
		modifiers: Array[StatModifier],
		buff_ids_by_item: Dictionary
) -> void:
	if quantity <= 0 or modifiers.is_empty():
		return

	var buff_ids: Array = buff_ids_by_item.get(item.id, [])

	for i in range(quantity):
		for modifier in modifiers:
			var buff_id: int = stats_component.add_buff(modifier)
			buff_ids.append(buff_id)

	buff_ids_by_item[item.id] = buff_ids

func remove_modifiers(
		item: ItemData,
		quantity: int,
		modifiers: Array[StatModifier],
		buff_ids_by_item: Dictionary
) -> void:
	if quantity <= 0 or not buff_ids_by_item.has(item.id):
		return

	var buff_ids: Array = buff_ids_by_item[item.id]
	var modifiers_per_item: int = modifiers.size()

	if modifiers_per_item == 0:
		return

	var buffs_to_remove: int = min(
			quantity * modifiers_per_item,
			buff_ids.size()
	)

	for i in range(buffs_to_remove):
		var buff_id: int = buff_ids.pop_back()
		stats_component.remove_buff(buff_id)

	if buff_ids.is_empty():
		buff_ids_by_item.erase(item.id)

func _on_stats_refreshed() -> void:
	inventory_size = stats_component.get_inventory_size()
	equipment_size = stats_component.get_equipment_inventory_size()
	rune_size = stats_component.get_rune_inventory_size()

	var i_size: int = (int)(inventory_size)
	while main_inventory.slots.size() != i_size:
		if main_inventory.slots.size() < i_size:
			main_inventory.add_slot(InventorySlot.SlotType.GENERIC)
		else:
			main_inventory.remove_slot(InventorySlot.SlotType.GENERIC)

	var ei_size: int = (int)(equipment_size)
	while equipment_inventory.slots.size() != ei_size:
		if equipment_inventory.slots.size() < ei_size:
			equipment_inventory.add_slot(InventorySlot.SlotType.ARTIFACT)
		else:
			if equipment_inventory.slots.size() > 4:
				equipment_inventory.remove_slot(InventorySlot.SlotType.ARTIFACT)
			else:
				break

	var ri_size: int = (int)(rune_size)
	while rune_inventory.slots.size() != ri_size:
		if rune_inventory.slots.size() < ri_size:
			rune_inventory.add_slot(InventorySlot.SlotType.RUNE)
		else:
			rune_inventory.remove_slot(InventorySlot.SlotType.RUNE)
