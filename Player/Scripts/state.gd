class_name State extends Node

static var player : Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

#Entering state
func Enter() -> void:
	pass

#Exit state
func Exit() -> void:
	pass

#Happens during the _process update in current state
func Process(_delta : float) -> State:
	return null
	
	
#Phsics process update in current state
func Physics(_delta : float) -> State:
	return null
	
#Inpurt events in current state 
func HandleInput(_event : InputEvent) -> State:
	return null

