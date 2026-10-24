class_name HUD extends Node

var health_component : HealthComponent

@export var health_bar : StatBar

func set_health_component(in_health_component : HealthComponent) -> void:
	health_component = in_health_component
	health_component.health_changed.connect(update_health_bar)
	await get_tree().process_frame
	update_health_bar()

func update_health_bar() -> void:
	health_bar.update_value(health_component.health, health_component.max_health)
