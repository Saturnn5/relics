class_name StateWalk extends State

var movement_component: MovementComponent
var direction: Vector2

func _init(
		p_owner_entity: Entity,
		p_state_type: StateType.Type,
		p_input_layer_entry: InputLayerEntry,
		p_direction: Vector2
) -> void:
	super(p_owner_entity, p_state_type, p_input_layer_entry)
	movement_component = owner_entity.get_movement_component()
	direction = p_direction

func process(delta: float) -> int:	
	movement_component.set_has_input(direction)
	movement_component.update_velocity(direction, delta)
	
	if not action_buffer.consume(Action.Type.WALK):
		return StateType.Type.IDLE
	return StateType.Type.NULL
