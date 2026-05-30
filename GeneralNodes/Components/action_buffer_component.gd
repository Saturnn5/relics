class_name ActionBufferComponent extends Node

@export var action_lifetime : float = 0.2

var move_direction : Vector2 = Vector2.ZERO
var aim_direction : Vector2 = Vector2.DOWN

var actions : Array[BufferedAction] = []

func _process(delta : float) -> void:
	for action in actions:
		action.age += delta

	actions = actions.filter(
		func(action : BufferedAction):
			return action.age < action_lifetime
	)

func push(
	action : int,
	direction : Vector2 = Vector2.ZERO
) -> void:
	actions.append(
		BufferedAction.new(
			action,
			direction
		)
	)

func consume(action_type : int) -> bool:
	for i in range(actions.size()):
		if actions[i].action == action_type:
			actions.remove_at(i)
			return true

	return false

func consume_action(
	action_type : int
) -> BufferedAction:
	for i in range(actions.size()):
		if actions[i].action == action_type:
			var cmd := actions[i]
			actions.remove_at(i)
			return cmd

	return null

func consume_latest(
	action_type : int
) -> BufferedAction:

	for i in range(actions.size() - 1, -1, -1):
		if actions[i].action == action_type:
			var cmd := actions[i]
			actions.remove_at(i)
			return cmd

	return null

func has(action_type : int) -> bool:
	for action in actions:
		if action.action == action_type:
			return true

	return false

func clear() -> void:
	actions.clear()
