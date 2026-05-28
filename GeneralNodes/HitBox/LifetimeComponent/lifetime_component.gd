class_name LifetimeComponent extends Node

var owner_node : Node

func _ready() -> void:
	owner_node = get_parent()

func start_lifetime(duration : float) -> void:
	_destroy_after(duration)

func _destroy_after(duration : float) -> void:
	await get_tree().create_timer(duration).timeout

	if is_instance_valid(owner_node):
		owner_node.queue_free()