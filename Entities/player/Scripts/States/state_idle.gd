class_name State_Idle extends State

@onready var walk : State = $"../Walk"
@onready var attack : State = $"../Attack"
@onready var dash : State = $"../Dash"

# What happens when the state is entered
func Enter() -> void:
	pass

# What happens when the state is exited
func Exit() -> void:
	pass

# Happens during the _process update in current state
func Process(_delta : float) -> State:
	if player.direction != Vector2.ZERO:
		return walk
	
	player.velocity = Vector2.ZERO
	
	return null
	
# Phsics process update in current state
func Physics(_delta : float) -> State:
	return null
	
# Input events in current state 
func HandleInput(_event : InputEvent) -> State:
	if _event.is_action_pressed("dash"):
		return dash
		
	if _event.is_action_pressed("lmb"):
		return attack
	return null
