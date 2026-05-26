class_name EnemyStateWander extends EnemyState

@export var wander_speed : float = 20.0

@export_category("AI")
@export var state_duration_min : float = 0.5
@export var state_duration_max : float = 1.5
@export var next : EnemyState

var _timer : float = 0.0
var _direction : Vector2

# called on initialization of state
func init() -> void:
	pass

# called on enter state
func enter() -> void:
	enemy.velocity = Vector2.ZERO
	_timer = randf_range(state_duration_min, state_duration_max)
	
	var angle = randf_range(0.0, TAU)
	_direction = Vector2(cos(angle), sin(angle))
	enemy.set_direction(_direction)
	enemy.velocity = _direction * wander_speed
	pass

# called on exit state
func exit() -> void:
	pass

# called every update
func process(delta : float) -> EnemyState:
	_timer -= delta
	if _timer <= 0:
		return next
	return null

# called for physics
func physics(_delta : float) -> EnemyState:
	return null
