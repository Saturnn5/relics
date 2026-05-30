class_name EnemyStateAttack extends State

@onready var idle : State = $"../Idle"
@onready var wander : State = $"../Wander"

@onready var attack_component : AttackComponent = $"../../AttackComponent"
@onready var movement_component : MovementComponent = $"../../MovementComponent"
@onready var detection_component : DetectionComponent = $"../../DetectionComponent"

@export_category("AI")
@export var search_time_max : float = 1.5
@export var search_time : float = 0.0
@export var pause_time_max : float = 0.75
@export var pause_time : float = 0.0

func _ready() -> void:
	state_type = StateType.Type.ATTACK

# What happens when the state is entered
func enter() -> void:
	if !detection_component.has_target():
		return
	search_time = 0
	pause_time = 0
	movement_component.start_attacking()
	pass

# Happens during the _process update in current state
func process(_delta : float) -> int:
	if !attack_component.attacking:
		if detection_component.has_target():
			pause_time += _delta
			if pause_time > pause_time_max:
				do_attack()
		else:
			search_time += _delta
			if search_time > search_time_max:
				return StateType.Type.IDLE
	return StateType.Type.NULL

func exit() -> void:
	movement_component.end_attacking()
	pass

func do_attack() -> void:
	var dir = (
		detection_component.get_target().global_position
		- owner.global_position
	).normalized()
	attack_component.attack(dir)
