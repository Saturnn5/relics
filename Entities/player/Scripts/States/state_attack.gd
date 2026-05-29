class_name StateAttack extends State

@onready var idle : State = $"../Idle"
@onready var walk : State = $"../Walk"
@onready var dash : State = $"../Dash"

@onready var attack_component : AttackComponent = $"../../AttackComponent"
@onready var movement_component : MovementComponent = $"../../MovementComponent"

var queued_attack : bool = false

# What happens when the state is entered
func enter() -> void:
	queued_attack = false
	attack_component.attack()
	movement_component.start_attacking()
	pass

# Happens during the _process update in current state
func process(_delta : float) -> State:
	# queue combo input
	if !attack_component.attacking:
		if queued_attack:
			attack_component.attack()
			queued_attack = false
			return null
		
		if attack_component.get_owner_direction_normalized() == Vector2.ZERO:
			return idle
		else:
			return walk
	return null

func exit() -> void:
	queued_attack = false
	movement_component.end_attacking()
	pass

# Input events in current state 
func handleInput(_event : InputEvent) -> State:
	if _event.is_action_pressed("dash"):
		return dash
	
	if _event.is_action_pressed("lmb"):
		queued_attack = true
	return null
