class_name GameManager extends Node

@export var player_scene : PackedScene

var player : Node

@onready var world : Node = $"../World"
@onready var ui_manager : UIManager = $"../UI"

func _ready() -> void:
	spawn_player()
	
	setup_ui()

func spawn_player() -> void:
	player = player_scene.instantiate()
	
	world.add_child(player)
	
	player.global_position = Vector2(100, 100)
	

func setup_ui() -> void:
	ui_manager.initialize(
		player.inventory_component
	)
