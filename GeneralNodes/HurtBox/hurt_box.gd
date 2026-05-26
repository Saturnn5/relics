class_name HurtBox extends Area2D

var attack : Attack

func _ready() -> void:
	area_entered.connect(AreaEntered)
	pass

func _process(_delta: float) -> void:
	pass

func AreaEntered(a : Area2D) -> void:
	if a is HitBox:
		a.TakeAttack(attack)
	pass

func initialize(in_attack : Attack) -> void:
	attack = in_attack
	pass