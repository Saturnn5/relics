class_name StateMove extends State

var movement_component: MovementComponent

func _init(
		p_owner_entity: Entity,
		p_buffered_action: BufferedAction,
		p_input_layer_entry: InputLayerEntry,
) -> void:
	super(p_owner_entity, p_buffered_action, p_input_layer_entry)
	movement_component = owner_entity.get_movement_component()

func enter() -> void:
	movement_component.set_has_input(buffered_action.direction)

func process_action(action: BufferedAction) -> State:
	if can_be_interupdted_by(action.action):
		return ObjectFactory.make_state(owner_entity, action, input_layer_entry)
	# update movement direction if action is a move action
	movement_component.set_has_input(action.direction)
	return null
