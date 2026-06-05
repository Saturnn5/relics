class_name State extends Node

var state_type : StateType.Type

@onready var action_buffer : ActionBufferComponent = $"../../ActionBufferComponent" if $"../..".has_node("ActionBufferComponent") else null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# What happens when the state is entered
func enter() -> void:
	pass

# What happens when the state is exited
func exit() -> void:
	pass

# Happens during the _process update in current state
func process(_delta : float) -> int:
	return StateType.Type.NULL
	
# Phsics process update in current state
func physics(_delta : float) -> int:
	return StateType.Type.NULL
	
# Input events in current state 
func handle_input(_event : InputEvent) -> int:
	return StateType.Type.NULL

