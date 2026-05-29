class_name State extends Node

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
func process(_delta : float) -> State:
	return null
	
	
# Phsics process update in current state
func physics(_delta : float) -> State:
	return null
	
# Input events in current state 
func handle_input(_event : InputEvent) -> State:
	return null

