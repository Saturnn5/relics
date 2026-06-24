class_name AttackMove extends Resource

var actions : Array[AttackAction] = []

func add_action(action : AttackAction):
	actions.append(action)

func remove_action(ind : int):
	actions.pop_at(ind)