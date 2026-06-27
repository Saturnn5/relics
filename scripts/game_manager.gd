class_name GameManager extends Node

@export var player_scene : PackedScene

var player : Node

@onready var world : Node = $"../World"
@onready var ui_manager : UIManager = $"../UI"

func _ready() -> void:
	DragManager.world_root = world
	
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
	var pickup2 : ItemPickup = preload("res://scripts/pickups/item_pickup.tscn").instantiate()

	pickup.global_position = Vector2(150, 150)
	pickup2.global_position = Vector2(160, 150)

	world.add_child(pickup)
	world.add_child(pickup2)

	pickup.initialize(preload("res://data/items/scrap/scrap_basic.tres"), 20)
	pickup2.initialize(preload("res://data/items/scrap/scrap_basic.tres"), 20)
