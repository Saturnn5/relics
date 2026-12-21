class_name LifetimeComponent extends RefCounted

var owner_node: Node

signal on_expired

func _init(p_owner: Node) -> void:
	owner_node = p_owner

func start_lifetime(duration: float) -> void:
	var tree: SceneTree = owner_node.get_tree()
	var timer: SceneTreeTimer = tree.create_timer(duration)

	timer.timeout.connect(timeout)

func timeout() -> void:
	if is_instance_valid(owner_node):
		on_expired.emit()
		owner_node.queue_free()
