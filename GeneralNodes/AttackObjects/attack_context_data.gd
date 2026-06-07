class_name AttackContextData

var initiator : Entity
@export var direction : Vector2
@export var position : Vector2

func _init(
	p_initiator : Entity,
	p_direction : Vector2,
	p_position : Vector2
) -> void:
	initiator = p_initiator
	direction = p_direction
	position = p_position