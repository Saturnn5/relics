class_name EntityStateMachine extends Node

var states : Dictionary = {}
var current_state : State

@export var starting_state : StateType.Type = StateType.Type.IDLE

func _ready() -> void:
	_collect_states()
	initialize(starting_state)

func _collect_states() -> void:
	for child in get_children():
		if child is State:
			states[child.state_type] = child
			#child.state_machine = self

func initialize(start_state_type : int) -> void:
	var start_state : State = states.get(start_state_type)

	if start_state == null:
		push_error("Invalid start state")
		return

	current_state = start_state
	current_state.enter()

func _process(delta: float) -> void:
	if current_state == null:
		return

	var next_type := current_state.process(delta)

	if next_type != StateType.Type.NULL:
		switch_state(next_type)

func _physics_process(delta: float) -> void:
	if current_state == null:
		return

	current_state.physics(delta)

func _input(event: InputEvent) -> void:
	if current_state == null:
		return

	current_state.handle_input(event)

func switch_state(next_type : int) -> void:
	if not states.has(next_type):
		push_warning("State not found: %s" % next_type)
		return

	var next_state : State = states[next_type]

	if next_state == current_state:
		return

	current_state.exit()
	current_state = next_state
	current_state.enter()
