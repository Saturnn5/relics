class_name EnemyState extends Node

var enemy : Enemy
var state_machine : EnemyStateMachine 

# called on initialization of state
func init() -> void:
	pass

# called on enter state
func enter() -> void:
	pass

# called on exit state
func exit() -> void:
	pass

# called every update
func process(_delta : float) -> EnemyState:
	return null

# called for physics
func physics(_delta : float) -> EnemyState:
	return null
