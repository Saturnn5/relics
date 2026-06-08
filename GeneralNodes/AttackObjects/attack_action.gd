class_name AttackAction extends Resource

var timing : AttackTimingData
var hitbox : AttackHitboxData
var dash : AttackDashData
var movement : AttackMovementData

var spawned_attacks : Array[AttackSpawnData] = []
var on_expire_move : AttackMove

func _init(
	p_timing : AttackTimingData,
	p_hitbox : AttackHitboxData,
	p_dash : AttackDashData = null,
	p_movement : AttackMovementData = null,
) -> void:
	timing = p_timing
	hitbox = p_hitbox
	dash = p_dash
	movement = p_movement