class_name EnemyController extends ControllerComponent

@export_category("Wander AI")
@export var wander_time : float = 1.0

@export_category("Combat AI")
@export var attack_range : float = 30.0
@export var search_time_max : float = 1.5
@export var think_attack_interval : float = 0.5

@onready var detection : DetectionComponent = $"../DetectionComponent"

var _wander_timer : float = 0.0
var _search_timer : float = 0.0
var _attack_timer : float = 0.0

func _process(delta: float) -> void:
	_update_target_memory(delta)

	if _has_effective_target():
		_handle_combat(delta)
	else:
		_handle_wander(delta)

func _update_target_memory(delta: float) -> void:
	if detection.has_target():
		_search_timer = 0.0
	else:
		_search_timer += delta

func _has_effective_target() -> bool:
	return detection.has_target() or _search_timer < search_time_max

func _handle_combat(delta : float) -> void:
	var target : Entity = detection.get_target()
	if target == null:
		return

	var dir : Vector2 = (target.global_position - entity.global_position).normalized()
	var dist : float = target.global_position.distance_to(entity.global_position)

	# continuous intent
	action_buffer.move_direction = dir
	action_buffer.aim_direction = dir

	# discrete intent
	_attack_timer -= delta
	if dist <= attack_range and _attack_timer > think_attack_interval:
		action_buffer.push(Action.Type.ATTACK)

func _handle_wander(delta: float) -> void:
	_wander_timer -= delta

	if _wander_timer <= 0:
		_wander_timer = wander_time

		var angle := randf_range(0.0, TAU)
		action_buffer.move_direction = Vector2(cos(angle), sin(angle))