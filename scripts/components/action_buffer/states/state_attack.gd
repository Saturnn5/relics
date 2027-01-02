class_name StateAttack extends State
	
func enter() -> void:
	owner_entity.get_component(AttackComponent).attack(buffered_action.direction)
	owner_entity.get_component(AttackComponent).attack_ended.connect(action_buffer.end_state)
