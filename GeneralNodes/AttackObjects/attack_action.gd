class_name AttackAction

var foreswing : float
var active_time : float
var backswing : float

var attack : Attack
var hitbox_size : Vector2
var hitbox_offset : Vector2

var dash_distance : float
var dash_duration : float
var dash_curve : Curve
var dash_starts_on : String = "foreswing"
# foreswing / active / backswing

var face_input_direction : bool = true
var lock_movement : bool = true
var stop_on_hit : bool = false

func _init(
	p_foreswing : float,
	p_active_time : float,
	p_backswing : float,
	p_attack : Attack,
	p_hitbox_size : Vector2,
	p_hitbox_offset : Vector2,

	p_dash_distance : float = 0.0,
	p_dash_duration : float = 0.0,
	p_dash_curve : Curve = null,
	p_dash_starts_on : String = "foreswing",

	p_face_input_direction : bool = true,
	p_lock_movement : bool = true,
	p_stop_on_hit : bool = false
) -> void:
	foreswing = p_foreswing
	active_time = p_active_time
	backswing = p_backswing

	attack = p_attack

	hitbox_size = p_hitbox_size
	hitbox_offset = p_hitbox_offset

	dash_distance = p_dash_distance
	dash_duration = p_dash_duration
	dash_curve = p_dash_curve
	dash_starts_on = p_dash_starts_on

	face_input_direction = p_face_input_direction
	lock_movement = p_lock_movement
	stop_on_hit = p_stop_on_hit