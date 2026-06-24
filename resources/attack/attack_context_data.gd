class_name AttackContextData extends Resource

var initiator : Entity
var direction : Vector2
var position : Vector2

var chain : AttackChainData

func _init(
	p_initiator : Entity,
	p_direction : Vector2,
	p_position : Vector2
) -> void:
	initiator = p_initiator
	direction = p_direction
	position = p_position