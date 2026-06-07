class_name EnemyController extends ControllerComponent

@export_category("Wander AI")
@export var wander_time : float = 1.0
@export var pause_time : float = 1.0

@export_category("Combat AI")
@export var attack_range : float = 15.0
@export var attack_speed : float = 0.5
@export var investigate_range : float = 5.0
@export var search_time_max : float = 1.5
@export var investigation_completion : float = 0.8


@onready var detection : DetectionComponent = $"../DetectionComponent"

var _wander_timer : float = 0.0
var _pause_timer : float = 0.0
var _search_timer : float = 0.0
var _attack_timer : float = 0.0

var _last_known_target_position : Vector2
var _last_known_target_direction : Vector2
var _last_known_target_velocity : Vector2
var _search_position : Vector2

func _process(delta: float) -> void:
	_update_target_memory(delta)

	if _has_effective_target():
		_handle_combat(delta)
	elif _search_timer < search_time_max:
		_handle_investigate(delta)
	else:
		_handle_wander(delta)

func _update_target_memory(delta: float) -> void:
	if detection.has_target():
		var target : Entity = detection.get_target()
		
		var movement : Vector2 = target.global_position - _last_known_target_position
		
		_last_known_target_position = target.global_position
		_last_known_target_velocity = target.velocity
		
		if movement.length_squared() > 4.0:
			_last_known_target_direction = movement.normalized()

		_search_timer = 0.0
	else:
		if _search_timer == 0:
			_search_position = (
				_last_known_target_position + _last_known_target_velocity * investigation_completion
			)
		_search_timer += delta

func _has_effective_target() -> bool:
	return detection.has_target() or _search_timer < search_time_max

func _handle_investigate(_delta : float) -> void:
	var target : Entity = detection.get_target()
	if target == null:
		return
	
	var dir : Vector2 = (_search_position - entity.global_position).normalized()
	
	action_buffer.move_direction = dir
	action_buffer.aim_direction = dir

func _handle_combat(delta : float) -> void:
	var target : Entity = detection.get_target()
	if target == null:
		return

	var dir : Vector2 = (target.global_position - entity.global_position).normalized()
	var dist : float = target.global_position.distance_to(entity.global_position)

	action_buffer.move_direction = dir
	action_buffer.aim_direction = dir

	_attack_timer -= delta
	
	if dist <= attack_range and _attack_timer <= attack_speed:
		_attack_timer = attack_speed
		action_buffer.push(Action.Type.ATTACK)

func _handle_wander(delta: float) -> void:
	_wander_timer -= delta

	if _wander_timer <= 0:
		_pause_timer -= delta
		action_buffer.move_direction = Vector2.ZERO
		if _pause_timer <= 0:
			_wander_timer = wander_time
			_pause_timer = pause_time

			if _last_known_target_direction != Vector2.ZERO:
				action_buffer.move_direction = _last_known_target_direction
				_last_known_target_direction = Vector2.ZERO
			else:
				var angle := randf_range(0.0, TAU)
				action_buffer.move_direction = Vector2(cos(angle), sin(angle))