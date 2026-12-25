class_name BufferedAction extends RefCounted

var action: Action.Type
var direction: Vector2
var birthday: float

func _init(
		p_command: Action.Type,
		p_direction: Vector2
) -> void:
	action = p_command
	direction = p_direction
	birthday = Time.get_ticks_msec()

func get_age(
		current_time: float = Time.get_ticks_msec()
) -> float:
	return current_time - birthday