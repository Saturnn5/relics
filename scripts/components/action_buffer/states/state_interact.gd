class_name StateInteract extends State

var interaction_component: InteractionComponent

var queued_interaction: bool

func _init(
		p_owner_entity: Entity,
		p_state_type: StateType.Type,
		p_input_layer_entry: InputLayerEntry
) -> void:
	super(p_owner_entity, p_state_type, p_input_layer_entry)
	queued_interaction = false
	interaction_component = owner_entity.get_component(InteractionComponent)

func enter() -> void:
	queued_interaction = false

	interaction_component.start_interaction()

func process(_delta: float) -> int:
	if action_buffer.consume(Action.Type.INTERACT):
		queued_interaction = true

	if interaction_component.interacting:
		return StateType.Type.NULL

	if queued_interaction:
		queued_interaction = false

		interaction_component.start_interaction()

		return StateType.Type.NULL

	return StateType.Type.IDLE
