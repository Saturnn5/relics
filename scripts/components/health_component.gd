class_name HealthComponent extends Node

@export var max_health : float
var health : float

signal take_damage(damage : float)
signal on_death()

@onready var stats_component: StatsComponent = $"..".get_node("StatsComponent")

func _ready() -> void:
	stats_component.stats_refreshed.connect(_on_stats_refreshed)
	await get_tree().process_frame
	_on_stats_refreshed()
	health = max_health
	pass

func attacked(attack: Attack) -> void:
	health -= attack.damage
	take_damage.emit(attack.damage)
	
	if health <= 0:
		on_death.emit()
		get_parent().queue_free()
	pass

func _on_stats_refreshed() -> void:
	max_health = stats_component.get_max_health()
