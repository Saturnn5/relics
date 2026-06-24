class_name HurtingBox extends Area2D

@export var health_component : HealthComponent

signal hit_received(attack : Attack)

func apply_attack(attack: Attack) -> void:
	if health_component:
		hit_received.emit(attack)
		health_component.attacked(attack)