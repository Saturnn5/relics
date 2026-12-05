class_name GameManager extends Node

@export var player_scene: PackedScene

var player: Node

@onready var world: Node = $"../World"

func _ready() -> void:
	_spawn_player()

	_setup_ui()

	_spawn_test_items()

	#_spawn_shop_interactable()
	
	_spawn_merchant_npc()

func _spawn_player() -> void:
	player = player_scene.instantiate()

	world.add_child(player)

	player.global_position = Vector2(100, 100)


func _setup_ui() -> void:
	UiManager.initialize(
			player.inventory_component,
			player.health_component,
			player.stats_component,
			player.economy_component
	)

func spawn_item_pickup(
		item: ItemData,
		quantity: int,
		position: Vector2
) -> ItemPickup:
	var pickup: ItemPickup = preload("res://scripts/interactions/pickups/item_pickup.tscn").instantiate()
	pickup.global_position = position
	world.add_child(pickup)
	pickup.initialize(item, quantity)
	return pickup

func _spawn_test_items() -> void:	
	var pickup: ItemPickup = spawn_item_pickup(
			preload("res://data/items/scrap/scrap_basic.tres"),
			20,
			Vector2(150, 150)
	)
	var pickup2: ItemPickup = spawn_item_pickup(
			preload("res://data/items/scrap/scrap_basic_2.tres"),
			20,
			Vector2(175, 150)
	)
	var pickup3: ItemPickup = spawn_item_pickup(
			preload("res://data/items/scrap/scrap_basic_3.tres"),
			1,
			Vector2(200, 150)
	)

	var helm_data: EquipmentData = EquipmentData.new()
	helm_data.equipment_type = InventorySlot.SlotType.HELMET
	helm_data.on_equip_stat_modifiers = [
		StatModifier.new(StatModifier.StatType.armor, StatModifier.ModifierType.FLAT, 10)
	]
	# add equipment tag
	pickup.item.tags |= 4
	pickup.item.equipment_data = helm_data

	var relic_data: RelicData = RelicData.new()
	relic_data.on_pickup_stat_modifiers = [
		StatModifier.new(StatModifier.StatType.armor, StatModifier.ModifierType.MULTIPLICATIVE, 2)
	]
	pickup.item.relic_data = relic_data
	# add relic tag
	pickup.item.tags |= 2
	pickup.item.max_stack = 16

	var rune_data: RuneData = RuneData.new()
	rune_data.on_equip_stat_modifiers = [
		StatModifier.new(StatModifier.StatType.luck, StatModifier.ModifierType.ADDITIVE, 0.25)
	]
	pickup2.item.rune_data = rune_data
	# add rune tag
	pickup2.item.tags |= 8
	pickup2.item.max_stack = 16
	
	var relic_data2: RelicData = RelicData.new()
	relic_data2.on_pickup_stat_modifiers = [
		StatModifier.new(StatModifier.StatType.inventory_size, StatModifier.ModifierType.FLAT, 10),
		StatModifier.new(StatModifier.StatType.equipment_inventory_size, StatModifier.ModifierType.FLAT, 10),
		StatModifier.new(StatModifier.StatType.rune_inventory_size, StatModifier.ModifierType.FLAT, 10)
	]
	pickup3.item.relic_data = relic_data2
	# add relic tag
	pickup3.item.tags |= 2
	pickup3.item.max_stack = 16

func _spawn_shop_interactable() -> void:
	var size: int = 5
	var initial_items: Array[ItemData] = [
		preload("res://data/items/scrap/scrap_basic.tres"),
		preload("res://data/items/scrap/scrap_basic_2.tres"),
		preload("res://data/items/scrap/scrap_basic_3.tres"),
		preload("res://data/items/relics/relic1.tres"),
		preload("res://data/items/scrap/scrap_basic_3.tres"),
		]
	var item_quantities: Array[int] = [
		10,
		10,
		1,
		1,
		1
	]
	var custom_prices: Array[int] = [
		1,
		1,
		1,
		1,
		1
	]
	var shop: ShopInteractable = preload("res://scripts/interactions/shop_interactable/shop_interactable.tscn").instantiate()
	
	shop.global_position = Vector2(100, 100)
	world.add_child(shop)

	shop.initialize(size, initial_items, item_quantities, custom_prices)

func _spawn_merchant_npc() -> void:
	var npc: NPC = preload("res://scripts/entities/NPCs/NPC/npc.tscn").instantiate()

	var size: int = 5
	var initial_items: Array[ItemData] = [
		preload("res://data/items/scrap/scrap_basic.tres"),
		preload("res://data/items/scrap/scrap_basic_2.tres"),
		preload("res://data/items/scrap/scrap_basic_3.tres"),
		preload("res://data/items/relics/relic1.tres"),
		preload("res://data/items/scrap/scrap_basic_3.tres"),
		]
	var item_quantities: Array[int] = [
		10,
		10,
		1,
		1,
		1
	]
	var custom_prices: Array[int] = []
	#	1,
	#	1,
	#	1,
	#	1,
	#	1
	#]
	var shop_economy: EconomyComponent = EconomyComponent.new()
	shop_economy.add_coins(50)
	
	npc.global_position = Vector2(150, 100)
	world.add_child(npc)
	
	npc.initialize(size, initial_items, item_quantities, custom_prices, shop_economy)
	
	
	

	

	
