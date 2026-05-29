class_name StateIdle extends State

@onready var walk : State = $"../Walk"
@onready var attack : State = $"../Attack"
@onready var dash : State = $"../Dash"

@onready var movement_component : MovementComponent = $"../../MovementComponent"

# What happens when the state is entered
func enter() -> void:
	pass

# What happens when the state is exited
func exit() -> void:
	pass

# Happens during the _process update in current state
func process(_delta : float) -> State:
	if movement_component.owner_entity.direction != Vector2.ZERO:
		return walk
	
	movement_component.velocity = Vector2.ZERO
	
	return null
	
# Phsics process update in current state
func physics(_delta : float) -> State:
	return null
	
# Input events in current state 
func handle_input(_event : InputEvent) -> State:
	if _event.is_action_pressed("dash"):
		return dash
		
	if _event.is_action_pressed("lmb"):
		return attack
	return null
