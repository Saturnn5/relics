class_name PlayerStateWalk extends State

@export var move_speed : float = 100.0

@onready var movement_component : MovementComponent = $"../../MovementComponent"

func _ready() -> void:
	state_type = StateType.Type.WALK

# Happens during the _process update in current state
func process(delta : float) -> int:
	if action_buffer.consume(Action.Type.DASH):
		return StateType.Type.DASH
	if action_buffer.consume(Action.Type.ATTACK):
		return StateType.Type.ATTACK
	if movement_component.owner_entity.direction == Vector2.ZERO:
		return StateType.Type.IDLE;
	
	movement_component.move(movement_component.owner_entity.direction, delta)
	
	return StateType.Type.NULL