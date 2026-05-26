class_name State extends Node

static var player : Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# What happens when the state is entered
func Enter() -> void:
	pass

# What happens when the state is exited
func Exit() -> void:
	pass

# Happens during the _process update in current state
func Process(_delta : float) -> State:
	return null
	
	
# Phsics process update in current state
func Physics(_delta : float) -> State:
	return null
	
# Input events in current state 
func HandleInput(_event : InputEvent) -> State:
	return null

