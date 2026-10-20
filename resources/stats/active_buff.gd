class_name ActiveBuff extends RefCounted

var id: int
var modifier: StatModifier
var duration: float
var remaining_time: float

func _init(
		p_id: int,
		p_modifier: StatModifier,
		p_duration: float = -1.0
) -> void:
	id = p_id
	modifier = p_modifier
	duration = p_duration
	remaining_time = p_duration

func is_permanent() -> bool:
	return duration < 0.0