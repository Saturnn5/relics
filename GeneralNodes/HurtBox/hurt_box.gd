class_name HurtBox extends Area2D

var attack : Attack

func _ready() -> void:
	area_entered.connect(AreaEntered)
	pass

func initialize(p_attack : Attack, offset : Vector2, size : Vector2):
	attack = p_attack
	position = offset
	
	var collider : CollisionShape2D = CollisionShape2D.new()
	var rect : RectangleShape2D = RectangleShape2D.new()
	rect.size = size
	collider.shape = rect
	add_child(collider)

func AreaEntered(a : Area2D) -> void:
	if a is HitBox:
		a.ApplyAttack(attack)
	pass
