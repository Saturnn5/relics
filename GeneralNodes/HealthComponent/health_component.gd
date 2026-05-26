class_name HealthComponent extends Node

@export var max_health : float = 10.0
var health : float

signal TakeDamage(damage : float)
signal OnDeath()

func _ready() -> void:
	health = max_health
	pass

func attacked(attack: Attack) -> void:
	health -= attack.damage
	TakeDamage.emit(attack.damage)
	
	if health <= 0:
		OnDeath.emit()
		get_parent().queue_free()
	pass
