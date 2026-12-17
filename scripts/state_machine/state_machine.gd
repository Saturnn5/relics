class_name StateMachine extends Node

@export var starting_state: StateType.Type = StateType.Type.IDLE

signal on_state_changed(State)

var states: Dictionary = {}
var current_state: State
var action_priority: Dictionary = {
	Action.Type.DASH: StateType.Type.DASH,
	Action.Type.ATTACK: StateType.Type.ATTACK,
	Action.Type.INTERACT: StateType.Type.INTERACT,
}

@onready var action_buffer: ActionBufferComponent = $"../ActionBufferComponent" if $"..".has_node(
		"ActionBufferComponent") else null
@onready var input_controller: StateMachineInputController = $"StateMachineInputController" if has_node(
		"StateMachineInputController") else null

func _ready() -> void:
	_collect_states()
	# if this is true, we know it's attached to the player
	if input_controller != null:
		input_controller.initialize(self)
		
	initialize(starting_state)

func _collect_states() -> void:
	for child in get_children():
		if child is State:
			states[child.state_type] = child
			#child.state_machine = self

func initialize(start_state_type: int) -> void:
	var start_state: State = states.get(start_state_type)

	if start_state == null:
		push_error("Invalid start state")
		return

	current_state = start_state
	current_state.enter()
	on_state_changed.emit(current_state)

func _process(delta: float) -> void:
	var next_type: int = current_state.process(delta)

	if next_type != StateType.Type.NULL:
		switch_state(next_type)
		return

	# Handles action states: dash, attack, interact in that order
	for action in action_priority.keys():
		if action_buffer.consume(action):
			switch_state(action_priority[action])
			return

	if action_buffer.move_direction != Vector2.ZERO:
		switch_state(StateType.Type.WALK)
		return

func _physics_process(delta: float) -> void:
	if current_state == null:
		return

	current_state.physics(delta)

func switch_state(next_type: int) -> void:
	if not states.has(next_type):
		push_warning("State not found: %s" % next_type)
		return

	var next_state: State = states[next_type]

	if next_state == current_state:
		return

	current_state.exit()
	current_state = next_state
	current_state.enter()
	on_state_changed.emit(current_state)
