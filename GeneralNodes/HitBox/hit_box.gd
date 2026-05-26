class_name HitBox extends Area2D

signal Attacked(attack : Attack)

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	pass

func TakeAttack(attack: Attack) -> void:
	Attacked.emit(attack)
	
