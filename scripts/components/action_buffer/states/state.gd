class_name State extends RefCounted

var owner_entity: Entity
var action_buffer: ActionBufferComponent

var state_type: StateType.Type

var input_layer_entry: InputLayerEntry

func _init(
		p_owner_entity: Entity,
		p_state_type: StateType.Type,
		p_input_layer_entry: InputLayerEntry
) -> void:
	owner_entity = p_owner_entity
	action_buffer = owner_entity.get_action_buffer()
	state_type = p_state_type
	input_layer_entry = p_input_layer_entry

# What happens when the state is entered
func enter() -> void:
	pass

# What happens when the state is exited
func exit() -> void:
	pass

# Happens during the _process update in current state
func process(_delta: float) -> int:
	return StateType.Type.NULL

func can_be_interupdted_by(_next: StateType.Type) -> bool:
	return true

# Returns true if the state has input restrictions
func has_input_restrictions() -> bool:
	return (
		not input_layer_entry.allowed_input_groups.is_empty()
		or not input_layer_entry.consumed_input_groups.is_empty()
		or input_layer_entry.blocks_lower_layers
	)

