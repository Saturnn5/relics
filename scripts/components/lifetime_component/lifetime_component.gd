class_name LifetimeComponent extends Node

var owner_node : Node

signal on_expired

func _ready() -> void:
	owner_node = get_parent()

func re_owner(p_owner : Node) -> void:
	owner_node = p_owner

func start_lifetime(duration : float) -> void:
	_destroy_after(duration)

func _destroy_after(duration : float) -> void:
	await get_tree().create_timer(duration).timeout

	if is_instance_valid(owner_node):
		on_expired.emit()
		owner_node.queue_free()