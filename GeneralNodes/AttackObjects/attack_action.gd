class_name AttackAction extends Resource

var initiator : Entity
var timing : AttackTimingData
var hitbox : AttackHitboxData
var dash : AttackDashData
var movement : AttackMovementData

func _init(
	p_timing : AttackTimingData,
	p_hitbox : AttackHitboxData,
	p_dash : AttackDashData = null,
	p_movement : AttackMovementData = null
) -> void:
	timing = p_timing
	hitbox = p_hitbox
	dash = p_dash
	movement = p_movement