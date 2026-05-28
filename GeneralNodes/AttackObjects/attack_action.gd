class_name AttackAction extends Resource

var timing : AttackTimingData
var hitbox : AttackHitboxData
var movement : AttackDashData

func _init(
	p_timing : AttackTimingData,
	p_hitbox : AttackHitboxData,
	p_movement : AttackDashData = null
) -> void:
	timing = p_timing
	hitbox = p_hitbox
	movement = p_movement