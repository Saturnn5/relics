class_name ActionBufferComponent extends EntityComponent

@export var action_lifetime: float = 0.2

signal on_state_changed(State)

var move_direction: Vector2 = Vector2.ZERO
var aim_direction: Vector2 = Vector2.DOWN

var actions: Array[BufferedAction] = []
# ordered by action priority
var action_priority: Array[Action.Type] = [
	Action.Type.DASH,
	Action.Type.SPELL,
	Action.Type.ATTACK,
	Action.Type.INTERACT,
	Action.Type.MOVE,
	Action.Type.IDLE
]

var states: Dictionary

var current_state: State

var action_to_state: Dictionary = {
	Action.Type.DASH: State.Type.DASH,
	Action.Type.ATTACK: State.Type.ATTACK,
	Action.Type.INTERACT: State.Type.INTERACT,
	}

var input_controller: InputLayerHandler

func _init(
		p_owner_entity: Entity,
		has_input_controller: bool,
		p_states: Array[State]
) -> void:
	super(p_owner_entity)
	states = {}
	current_state = null

	if has_input_controller:
		input_controller = InputLayerHandler.new(self)

	for state in p_states:
		register_state(state)

	switch_state(p_states[0].state_type)

func push(
		action: Action.Type,
		direction: Vector2=Vector2.ZERO
) -> void:
	var action_i: int = actions.size() - 1
	var priority_max: int = action_priority.find(action)
	
	while action_i >= 0:
		if action_priority.find(actions[action_i].action) < priority_max:
			break

		action_i -= 1
	# TODO: insert at (i + 1)?
	actions.insert(action_i, BufferedAction.new(action, direction))

func clear() -> void:
	actions.clear()

func register_state(state: State) -> void:
	states[state.state_type] = state

func takes_priority(a: Action.Type, b: Action.Type) -> bool:
	return action_priority.find(a) < action_priority.find(b)

func switch_state(next_type: State.Type) -> void:
	var state: State = states.get(next_type, null)
	if state == null: return

	change_to(state)

func change_to(next_state: State) -> void:
	if next_state == current_state: return

	if not current_state.can_be_interupted_by(next_state): return

	var next_actions: Array[BufferedAction] = []

	if current_state != null:
		next_actions = current_state.exit()

	current_state = next_state
	current_state.enter()
	on_state_changed.emit(current_state)
	
	while next_actions.size() > 0:
		process_action(next_actions)

func process_action(p_actions: Array[BufferedAction] = actions) -> void:
	change_to(current_state.process_action(p_actions.pop_back()))

func process(delta: float) -> void:
	# action processing
	var current_time: float = Time.get_ticks_msec()
	# remove any actions that have expired
	actions = actions.filter(
			func(p_action: BufferedAction):
				return p_action.get_age(current_time) < action_lifetime
	)
	# state processing
	# consume actions and push them to the state
	while actions.size() > 0:
		process_action()
	# if current state returns a state, switch to it
	var next_type: int = current_state.process(delta)
	if next_type != State.Type.NULL:
		switch_state(next_type)
		return