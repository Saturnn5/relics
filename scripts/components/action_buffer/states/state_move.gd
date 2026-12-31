class_name StateMove extends State

var movement_component: MovementComponent

func _init(
		p_owner_entity: Entity,
		p_buffered_action: BufferedAction,
		p_input_layer_entry: InputLayerEntry,
) -> void:
	super(p_owner_entity, p_buffered_action, p_input_layer_entry)
	movement_component = owner_entity.get_component(MovementComponent)

func enter() -> void:
	movement_component.set_direction(buffered_action.direction)

func process_action(action: BufferedAction) -> State:
	if action.action == Action.Type.MOVE or can_be_interrupted_by(action.action):
		return ObjectFactory.make_state(owner_entity, action, input_layer_entry)
	# update movement direction if action is a move action
	movement_component.set_direction(action.direction)
	return null
