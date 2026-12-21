class_name State extends Node

var state_type: StateType.Type

var owner_entity: Entity
var action_buffer: ActionBufferComponent

var allowed_input_groups: Array[InputManager.InputGroup] = []
var consumed_input_groups: Array[InputManager.InputGroup] = []
var blocks_lower_layers: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	owner_entity = get_parent().get_parent()
	action_buffer = owner_entity.get_action_buffer()

# What happens when the state is entered
func enter() -> void:
	pass

# What happens when the state is exited
func exit() -> void:
	pass

# Happens during the _process update in current state
func process(_delta: float) -> int:
	return StateType.Type.NULL

# Physics process update in current state
func physics(_delta: float) -> int:
	return StateType.Type.NULL

# Returns true if the state has input restrictions
func has_input_restrictions() -> bool:
	return (
		not allowed_input_groups.is_empty()
		or not consumed_input_groups.is_empty()
		or blocks_lower_layers
	)	

