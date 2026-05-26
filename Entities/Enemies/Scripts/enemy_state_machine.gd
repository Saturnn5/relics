class_name EnemyStateMachine extends Node

var states : Array[EnemyState]
var prev_state : EnemyState
var curr_state : EnemyState

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	pass


func _process(delta: float) -> void:
	change_state(curr_state.process(delta))
	pass

func _physics_process(delta : float):
	change_state(curr_state.physics(delta))
	pass

func initialize(enemy : Enemy) -> void:
	states = []
	
	for c in get_children():
		if c is EnemyState:
			states.append(c)
	
	for s in states:
		s.enemy = enemy
		s.state_machine = self
		s.init()
	
	if states.size() > 0:
		change_state(states[0])
		process_mode = Node.PROCESS_MODE_INHERIT

func change_state(new_state : EnemyState) -> void:
	if new_state == null || new_state == curr_state:
		return
	
	if curr_state:
		curr_state.exit()

	#Current state is now old, so update it and run the new state
	prev_state = curr_state
	curr_state = new_state
	curr_state.enter()
