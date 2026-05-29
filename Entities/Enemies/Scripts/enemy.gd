class_name Enemy extends Entity

@export var hp : float = 5.0

func _ready() -> void:
	state_machine.initialize()
