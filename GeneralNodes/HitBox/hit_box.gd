class_name HitBox extends Area2D

@export var health_component : HealthComponent

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	pass

func TakeAttack(attack: Attack) -> void:
	if health_component:
		health_component.attacked(attack)
