class_name GameManager extends Node

@export var player_scene: PackedScene

var player: Node

@onready var world: Node = $"../World"

func _ready() -> void:
	spawn_player()

	setup_ui()

	spawn_test_items()

	spawn_shop_interactable()

func spawn_player() -> void:
	player = player_scene.instantiate()

	world.add_child(player)

	player.global_position = Vector2(100, 100)


func setup_ui() -> void:
	UiManager.initialize(
			player.inventory_component,
			player.health_component,
			player.stats_component,
			player.economy_component
	)

func spawn_test_items() -> void:
	var pickup: ItemPickup = preload("res://scripts/interactions/pickups/item_pickup.tscn").instantiate()
	var pickup2: ItemPickup = preload("res://scripts/interactions/pickups/item_pickup.tscn").instantiate()
	var pickup3: ItemPickup = preload("res://scripts/interactions/pickups/item_pickup.tscn").instantiate()

	pickup.global_position = Vector2(150, 150)
	pickup2.global_position = Vector2(174, 150)
	pickup3.global_position = Vector2(198, 150)

	world.add_child(pickup)
	world.add_child(pickup2)
	world.add_child(pickup3)

	pickup.initialize(preload("res://data/items/scrap/scrap_basic.tres"), 20)
	pickup2.initialize(preload("res://data/items/scrap/scrap_basic_2.tres"), 20)
	pickup3.initialize(preload("res://data/items/scrap/scrap_basic_3.tres"), 20)

	var helm_data: EquipmentData = EquipmentData.new()
	helm_data.equipment_type = InventorySlot.SlotType.HELMET
	helm_data.on_equip_stat_modifiers = [
		StatModifier.new(StatModifier.StatType.interaction_range, StatModifier.ModifierType.FLAT, 10)]
	pickup.item.equipment_data = helm_data

	var relic_data: RelicData = RelicData.new()
	relic_data.on_pickup_stat_modifiers = [
		StatModifier.new(StatModifier.StatType.luck, StatModifier.ModifierType.MULTIPLICATIVE, 2)]
	pickup.item.relic_data = relic_data

	pickup.item.max_stack = 16

	var rune_data: RuneData = RuneData.new()
	rune_data.on_equip_stat_modifiers = [
		StatModifier.new(StatModifier.StatType.luck, StatModifier.ModifierType.ADDITIVE, 0.25)]
	pickup2.item.rune_data = rune_data
	pickup2.item.max_stack = 16

func spawn_shop_interactable() -> void:
	var size: int = 5
	var initial_items: Array[ItemData] = [
		preload("res://data/items/scrap/scrap_basic.tres"),
		preload("res://data/items/scrap/scrap_basic_2.tres"),
		preload("res://data/items/scrap/scrap_basic_3.tres"),
		preload("res://data/items/scrap/scrap_basic_3.tres"),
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
	var shop: ShopInteractable = preload("res://scripts/interactions/shop_interactable.tscn").instantiate()
	shop.initialize(size, initial_items, item_quantities, custom_prices)
	
	shop.global_position = Vector2(100, 100)
	world.add_child(shop)
	

	

	
