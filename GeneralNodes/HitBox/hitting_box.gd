class_name HittingBox extends Area2D

var attack : Attack

func _ready() -> void:
	area_entered.connect(AreaEntered)
	pass

func initialize(p_attack : Attack, offset : Vector2, size : Vector2, direction : Vector2):
	attack = p_attack
	
	if direction != Vector2.ZERO:
		rotation = direction.angle()
	else:
		rotation = 0.0
	
	position = offset.rotated(rotation - PI / 2)
	
	
	var collider : CollisionShape2D = CollisionShape2D.new()
	var rect : RectangleShape2D = RectangleShape2D.new()
	rect.size = size
	collider.shape = rect
	collider.debug_color = Color(1,0,0,0.5)
	# by default, hitboxes check against the player. This disables that
	# and checks against enemies
	set_collision_mask_value(2, false)
	set_collision_mask_value(9, true)
	
	add_child(collider)

func AreaEntered(a : Area2D) -> void:
	if a is HurtingBox:
		a.apply_attack(attack)
