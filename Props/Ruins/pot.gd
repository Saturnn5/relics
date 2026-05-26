class_name Pot extends Node2D

@export var max_health : float = 3
@export var health : float = 0

func _ready() -> void:
	$HitBox.Attacked.connect(Hit)
	health = max_health
	pass

func _process(_delta: float) -> void:
	pass

func Hit(attack : Attack):
	health -= attack.damage
	if health <= 0:
		queue_free()
