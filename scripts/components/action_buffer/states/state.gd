class_name State extends RefCounted

enum Type {
	NULL,
	IDLE,
	MOVE,
	ATTACK,
	DASH,
	INTERACT
}

var owner_entity: Entity
var action_buffer: ActionBufferComponent

var state_type: Type

var input_layer_entry: InputLayerEntry

var buffered_action: BufferedAction

var next_actions: Array[BufferedAction]

func _init(
		p_owner_entity: Entity,
		p_buffered_action: BufferedAction,
		p_input_layer_entry: InputLayerEntry,
) -> void:
	reset(p_owner_entity, p_buffered_action, p_input_layer_entry)

func reset(
		p_owner_entity: Entity,
		p_buffered_action: BufferedAction,
		p_input_layer_entry: InputLayerEntry
) -> void:
	owner_entity = p_owner_entity
	action_buffer = owner_entity.get_component(ActionBufferComponent)
	state_type = action_buffer.action_to_state[p_buffered_action.action]
	input_layer_entry = p_input_layer_entry
	buffered_action = p_buffered_action
	next_actions = []
# What happens when the state is entered
func enter() -> void:
	pass
# What happens when the state is exited
func exit() -> Array[BufferedAction]:
	var out: Array[BufferedAction] = next_actions
	ObjectFactory.free_state(self)
	return out

func can_be_interrupted_by(action: Action.Type) -> bool:
	return action_buffer.takes_priority(action, buffered_action.action)

func process_action(action: BufferedAction) -> State:
	if can_be_interrupted_by(action.action):
		return ObjectFactory.make_state(owner_entity, action, input_layer_entry)

	next_actions.push_back(action)
	return null
# Returns true if the state has input restrictions
func has_input_restrictions() -> bool:
	if input_layer_entry == null: return false
	return (
		not input_layer_entry.allowed_input_groups.is_empty()
		or not input_layer_entry.consumed_input_groups.is_empty()
		or input_layer_entry.blocks_lower_layers
	)
