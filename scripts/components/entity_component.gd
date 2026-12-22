class_name EntityComponent extends Component

var owner_entity: Entity

func _init(p_owner: Entity) -> void:
	owner_entity = p_owner