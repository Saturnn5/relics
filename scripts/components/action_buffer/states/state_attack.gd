class_name StateAttack extends State
	
func enter() -> void:
	owner_entity.get_attack_component().attack(buffered_action.direction)
