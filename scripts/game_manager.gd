class_name GameManager extends Node

@export var player_scene : PackedScene

var player : Node

@onready var world : Node = $"../World"
@onready var ui_manager : UIManager = $"../UI"

func _ready() -> void:
	spawn_player()
	
	setup_ui()
	
	spawn_test_items()

func spawn_player() -> void:
	player = player_scene.instantiate()
	
	world.add_child(player)
	
	player.global_position = Vector2(100, 100)
	

func setup_ui() -> void:
	ui_manager.initialize(
		player.inventory_component
	)

func spawn_test_items() -> void:
	var pickup : ItemPickup = preload("res://scripts/pickups/item_pickup.tscn").instantiate()
	
	if pickup == null:
		push_error("ItemPickup scene did not instantiate with its script attached.")
		return

	pickup.global_position = Vector2(150, 150)

	world.add_child(pickup)

	pickup.set_item(preload("res://data/items/scrap/scrap_basic.tres"))
	pickup.quantity = 20
