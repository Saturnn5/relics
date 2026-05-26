class_name HealthComponent extends Node

@export var max_health : float = 10.0
var health : float

func _ready() -> void:
	health = max_health
	pass

func attacked(attack: Attack) -> void:
	health -= attack.damage
	if health <= 0:
		get_parent().queue_free()
	pass
