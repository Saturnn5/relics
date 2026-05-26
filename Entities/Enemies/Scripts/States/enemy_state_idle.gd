class_name EnemyStateIdle extends EnemyState

@export_category("AI")
@export var state_duration_min : float = 0.5
@export var state_duration_max : float = 1.5
@export var next : EnemyState

var _timer : float = 0.0

# called on initialization of state
func init() -> void:
	pass

# called on enter state
func enter() -> void:
	enemy.velocity = Vector2.ZERO
	_timer = randf_range(state_duration_min, state_duration_max)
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
