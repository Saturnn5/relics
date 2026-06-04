class_name PlayerStateAttack extends State

var queued_attack : bool = false

@onready var attack_component : AttackComponent = $"../../AttackComponent"
@onready var movement_component : MovementComponent = $"../../MovementComponent"

@onready var owner_entity : Entity = $"../.."

func _ready() -> void:
	state_type = StateType.Type.ATTACK

# What happens when the state is entered
func enter() -> void:
	queued_attack = false
	do_attack()
	movement_component.start_attacking()
	pass

# Happens during the _process update in current state
func process(_delta : float) -> int:
	if action_buffer.consume(Action.Type.DASH):
		return StateType.Type.DASH
	
	if action_buffer.consume(Action.Type.ATTACK):
		queued_attack = true

	# queue combo input
	if !attack_component.attacking:
		if queued_attack:
			do_attack()
			queued_attack = false
			return StateType.Type.NULL
		if attack_component.get_attack_direction_normalized() == Vector2.ZERO:
			return StateType.Type.IDLE
		else:
			return StateType.Type.WALK
	return StateType.Type.NULL

func exit() -> void:
	queued_attack = false
	movement_component.end_attacking()
	pass

func do_attack() -> void:
	attack_component.attack(action_buffer.aim_direction)
