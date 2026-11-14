class_name NPC extends Entity

func _ready() -> void:
	state_machine.initialize(StateType.Type.IDLE)