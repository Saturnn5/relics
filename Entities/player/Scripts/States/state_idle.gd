class_name StateIdle extends State

@onready var walk : State = $"../Walk"
@onready var attack : State = $"../Attack"
@onready var dash : State = $"../Dash"

@onready var movement_component : MovementComponent = $"../../MovementComponent"

func _ready() -> void:
	state_type = StateType.Type.IDLE

# Happens during the _process update in current state
func process(_delta : float) -> int:
	if action_buffer.consume(Action.Type.DASH):
		return StateType.Type.DASH
	if action_buffer.consume(Action.Type.ATTACK):
		return StateType.Type.ATTACK
	if movement_component.owner_entity.direction != Vector2.ZERO:
		return StateType.Type.WALK
	#movement_component.velocity = Vector2.ZERO	
	return StateType.Type.NULL
