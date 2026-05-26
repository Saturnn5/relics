class_name PlayerInteractionsHost extends Node2D

@onready var player : Player = $".."

func _ready() -> void:
	player.direction_changed.connect(UpdateDirection)
	pass

func UpdateDirection(new_direction : Vector2) -> void:

	if new_direction != Vector2.ZERO:
		rotation = new_direction.angle() - PI/2
	pass
