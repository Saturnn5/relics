extends Node

@export var max_health : float = 10.0
var health : float

func _ready() -> void:
	health = max_health

func damage(attack: Attack):
	pass
