class_name HitBox extends Area2D

signal Damaged(damage : float)

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	pass

func TakeDamage(damage : float) -> void:
	Damaged.emit(damage)
	print("TakeDamage: ", damage)
