class_name InputLayerHandler extends Component

var input_layer: InputLayerEntry

func _init(p_action_buffer: ActionBufferComponent) -> void:
	p_action_buffer.on_state_changed.connect(update_input_layer)

func update_input_layer(state: State) -> void:
	if input_layer != null:
		InputManager.remove_layer(input_layer)
		input_layer = null
	
	if not state.has_input_restrictions(): return
	
	input_layer = InputManager.push_layer(self)
	
	input_layer.allowed_groups = state.input_layer_entry.allowed_groups
	input_layer.consumed_groups = state.input_layer_entry.consumed_groups
	input_layer.blocks_lower_layers = state.input_layer_entry.blocks_lower_layers