class_name StateDash extends State

@export var dash_speed : float = 200.0
@export var dash_duration : float = 0.15

@onready var walk : State = $"../Walk"
@onready var movement_component : MovementComponent = $"../../MovementComponent"

var timer : float

func enter() -> void:
	movement_component.start_dashing()
	
	timer = dash_duration
	
	movement_component.dash(
		movement_component.owner_entity.direction,
		dash_speed
	)

func exit() -> void:
	movement_component.end_dashing()


func process(delta : float) -> State:
	timer -= delta

	if timer <= 0.0:
		return walk

	return null
