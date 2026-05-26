class_name HitBox extends Area2D

@export var health_component : HealthComponent

signal HitReceived(attack : Attack)

func ApplyAttack(attack: Attack) -> void:
	if health_component:
		HitReceived.emit(attack)
		health_component.attacked(attack)