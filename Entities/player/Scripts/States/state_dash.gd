class_name StateDash extends State

@export var dash_speed : float = 200.0
@export var dash_duration : float = 0.15

@onready var walk : State = $"../Walk"

var timer : float

func Enter() -> void:
	player.movement_component.lock_movement()
	
	timer = dash_duration
	
	player.movement_component.dash(
		player.input_direction,
		dash_speed
	)

func Exit() -> void:
	player.movement_component.unlock_movement()


func Process(delta : float) -> State:
	timer -= delta

	if timer <= 0.0:
		return walk

	return null