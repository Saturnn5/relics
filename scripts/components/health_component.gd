class_name HealthComponent extends Node

@export var max_health : float = 10.0
var health : float

signal take_damage(damage : float)
signal on_death()

func _ready() -> void:
	health = max_health
	pass

func attacked(attack: Attack) -> void:
	health -= attack.damage
	take_damage.emit(attack.damage)
	
	if health <= 0:
		on_death.emit()
		get_parent().queue_free()
	pass
