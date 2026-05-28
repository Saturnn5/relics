class_name State_Attack extends State

@export_range(1,20,0.5) var decelerate_speed : float = 5.0

@onready var idle : State = $"../Idle"
@onready var walk : State = $"../Walk"
@onready var dash : State = $"../Dash"

@onready var attack_component : AttackComponent = $"../../AttackComponent"

var queued_attack : bool = false

# What happens when the state is entered
func Enter() -> void:
	queued_attack = false
	attack_component.attack()
	pass

# Happens during the _process update in current state
func Process(_delta : float) -> State:
	# decelerate during attack
	player.velocity -= player.velocity * decelerate_speed * _delta
	
	# queue combo input
	if !attack_component.attacking:
		if queued_attack:
			attack_component.attack()
			queued_attack = false
			return null
		
		if player.direction == Vector2.ZERO:
			return idle
		else:
			return walk
	return null

func Exit() -> void:
	#queued_attack = false
	pass

# Input events in current state 
func HandleInput(_event : InputEvent) -> State:
	if _event.is_action_pressed("dash"):
		return dash
	
	if _event.is_action_pressed("lmb"):
		queued_attack = true
	return null
