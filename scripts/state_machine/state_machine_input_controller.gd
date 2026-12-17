class_name StateMachineInputController extends Node

var input_layer: InputLayerEntry

var state_machine: StateMachine

func initialize(p_state_machine: StateMachine) -> void:
	state_machine = p_state_machine
	state_machine.on_state_changed.connect(update_input_layer)

func update_input_layer(state: State) -> void:
	if input_layer != null:
		InputManager.remove_layer(input_layer)
		input_layer = null
	
	if not state.has_input_restrictions(): return
	
	input_layer = InputManager.push_layer(self)
	
	input_layer.allowed_groups = state.allowed_input_groups
	input_layer.consumed_groups = state.consumed_input_groups