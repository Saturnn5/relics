class_name EntityComponent extends Component

var owner_entity: Entity

func _init(p_owner: Entity) -> void:
	owner_entity = p_owner
	p_owner.register(self)
# used by entity for components that need a _process
# register with entity.register_for_process(self)
func process_component(_delta: float) -> void:
	pass