class_name HUD extends Node

var health_component : HealthComponent
var stats_component : StatsComponent

@onready var health_bar : StatBar = $HealthBar
@onready var stat_label : StatDisplay = $StatLabel


func set_health_component(
		in_health_component : HealthComponent,
		in_stats_component : StatsComponent
) -> void:
	health_component = in_health_component
	health_component.health_changed.connect(update_health_bar)
	stats_component = in_stats_component
	stats_component.on_stats_changed.connect(update_stat_label)
	await get_tree().process_frame
	update_health_bar()
	update_stat_label()

func update_health_bar() -> void:
	health_bar.update_value(health_component.health, health_component.max_health)

func update_stat_label() -> void:
	stat_label.update_value("Armor", stats_component.get_armor())
