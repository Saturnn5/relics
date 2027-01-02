class_name GameManager extends Node

@onready var world: Node = $"../World"

func _ready() -> void:
	#_spawn_player()

	#_setup_ui()

	#_spawn_test_items()
	
	#_spawn_merchant_npc()
	
	#var s: InventoryResource = InventoryResource.new()
	#s.items = []
	#s.size = 4
	var entity := Player.new()
	world.add_child(entity)
	entity.set_global_position(Vector2(100, 100))
	var comps: Array[Component] = ObjectFactory.make_components(
			entity, 
			[
				SpriteComponent,
				PlayerControllerComponent,
				ActionBufferComponent,
				MovementComponent,
				AttackComponent
			]
	)
	for comp in comps:
		entity.register(comp)

func _setup_ui() -> void:
	#UiManager.initialize(
	#		player.inventory_component,
	#		player.health_component,
	#		player.stats_component,
	#		player.economy_component
	#)
	pass

func spawn_item_pickup(
		item: ItemData,
		quantity: int,
		position: Vector2
) -> ItemPickup:
	var pickup: ItemPickup = ItemPickup.new(item, quantity, position)
	world.add_child(pickup.get_interaction_area())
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

func _spawn_merchant_npc() -> void:
	#var npc: NPC = preload("res://scripts/entities/NPCs/NPC/npc.tscn").instantiate()
#
	#var size: int = 5
	#var initial_items: Array[ItemData] = [
	#	preload("res://data/items/scrap/scrap_basic.tres"),
	#	preload("res://data/items/scrap/scrap_basic_2.tres"),
	#	preload("res://data/items/scrap/scrap_basic_3.tres"),
	#	preload("res://data/items/relics/relic1.tres"),
	#	preload("res://data/items/scrap/scrap_basic_3.tres"),
	#	]
	#var item_quantities: Array[int] = [
	#	10,
	#	10,
	#	1,
	#	1,
	#	1
	#]
	#var custom_prices: Array[int] = [
	##	1,
	##	1,
	##	1,
	##	1,
	##	1
	#]
	#var shop_economy: EconomyComponent = EconomyComponent.new()
	#shop_economy.add_coins(50)
	#
	#npc.global_position = Vector2(150, 100)
	#world.add_child(npc)
	#
	#npc.initialize(size, initial_items, item_quantities, custom_prices, shop_economy)
	pass
