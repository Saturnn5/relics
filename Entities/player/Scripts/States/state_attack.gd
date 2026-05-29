class_name StateAttack extends State

@onready var idle : State = $"../Idle"
@onready var walk : State = $"../Walk"
@onready var dash : State = $"../Dash"

@onready var attack_component : AttackComponent = $"../../AttackComponent"
@onready var movement_component : MovementComponent = $"../../MovementComponent"

@onready var owner_entity : Entity = $"../.."

var queued_attack : bool = false

# What happens when the state is entered
func enter() -> void:
	queued_attack = false
	do_attack()
	movement_component.start_attacking()
	pass

# Happens during the _process update in current state
func process(_delta : float) -> State:
	# queue combo input
	if !attack_component.attacking:
		if queued_attack:
			do_attack()
			queued_attack = false
			return null
		
		if attack_component.get_attack_direction_normalized() == Vector2.ZERO:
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

func do_attack() -> void:
	var dir: Vector2 = (get_viewport().get_mouse_position() - owner_entity.global_position).normalized()
	attack_component.attack(dir)
