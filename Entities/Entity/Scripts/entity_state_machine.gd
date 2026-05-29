class_name EntityStateMachine extends Node

var states: Array[State] = []

var previous_state: State
var current_state: State

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED

func initialize() -> void:
	states.clear()

	for child in get_children():
		if child is State:
			states.append(child)

	if states.size() > 0:
		change_state(states[0])
		process_mode = Node.PROCESS_MODE_INHERIT
	
func _process(delta: float) -> void:
	if current_state == null:
		return

	change_state(current_state.process(delta))

func _physics_process(delta: float) -> void:
	if current_state == null:
		return

	change_state(current_state.physics(delta))

func _unhandled_input(event: InputEvent) -> void:
	if current_state == null:
		return

	change_state(current_state.handle_input(event))

func change_state(new_state: State) -> void:
	if new_state == null:
		return

	if new_state == current_state:
		return

	if current_state:
		current_state.exit()

	previous_state = current_state
	current_state = new_state

	current_state.enter()
