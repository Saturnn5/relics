class_name State_Walk extends State

@export var move_speed : float = 100.0

@onready var idle : State = $"../Idle"
@onready var attack : State = $"../Attack"

# What happens when the state is entered
func Enter() -> void:
	pass

# What happens when the state is exited
func Exit() -> void:
	pass

# Happens during the _process update in current state
func Process(_delta : float) -> State:
	if player.direction == Vector2.ZERO:
		return idle;
	
	player.velocity = player.direction * move_speed
	
	return null
	
# Phsics process update in current state
func Physics(_delta : float) -> State:
	return null
	
# Input events in current state 
func HandleInput(_event : InputEvent) -> State:
	if _event.is_action_pressed("lmb"):
		return attack
	return null
