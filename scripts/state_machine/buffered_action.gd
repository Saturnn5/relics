class_name BufferedAction extends RefCounted

var action : int
var age : float = 0.0
var direction : Vector2

func _init(
	p_command : int,
	p_direction : Vector2
) -> void:
	action = p_command
	direction = p_direction