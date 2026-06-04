class_name PlayerStateDash extends State

@export var dash_speed : float = 200.0
@export var dash_duration : float = 0.15

@onready var movement_component : MovementComponent = $"../../MovementComponent"

var timer : float

func _ready() -> void:
	state_type = StateType.Type.DASH

func enter() -> void:
	movement_component.start_dashing()
	
	timer = dash_duration
	
	movement_component.dash(
		movement_component.owner_entity.direction,
		dash_speed
	)

func exit() -> void:
	movement_component.end_dashing()

func process(delta : float) -> int:
	timer -= delta

	if timer <= 0.0:
		return StateType.Type.WALK

	return StateType.Type.NULL
