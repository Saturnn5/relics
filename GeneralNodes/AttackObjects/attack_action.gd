class_name AttackAction

var foreswing : float
var active_time : float
var backswing : float

var attack : Attack
var hitbox_size : Vector2
var hitbox_offset : Vector2

var dash_direction : Vector2
var dash_speed : float

func _init(
	p_foreswing : float, 
	p_active_time : float, 
	p_backswing : float, 
	p_attack : Attack, 
	p_hitbox_size : Vector2, 
	p_hitbox_offset : Vector2
) -> void:
	foreswing = p_foreswing
	active_time = p_active_time
	backswing = p_backswing
	attack = p_attack
	hitbox_size = p_hitbox_size
	hitbox_offset = p_hitbox_offset