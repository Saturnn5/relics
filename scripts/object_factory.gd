extends Node

# states
var action_to_info: Dictionary = {
	Action.Type.IDLE: {
		"clazz": StateIdle,
		"pool": idle_state_pool
	},
	Action.Type.MOVE: {
		"clazz": StateMove,
		"pool": move_state_pool
	},
	Action.Type.ATTACK: {
		"clazz": StateAttack,
		"pool": attack_state_pool
	},
	Action.Type.DASH: {
		"clazz": StateDash,
		"pool": dash_state_pool
	},
	Action.Type.INTERACT: {
		"clazz": StateInteract,
		"pool": interact_state_pool
	},
}
var state_to_pool: Dictionary = {
	State.Type.IDLE: idle_state_pool,
	State.Type.MOVE: move_state_pool,
	State.Type.ATTACK: attack_state_pool,
	State.Type.DASH: dash_state_pool,
	State.Type.INTERACT: interact_state_pool,
}
var idle_state_pool: Array[State] = []
var move_state_pool: Array[State] = []
var attack_state_pool: Array[State] = []
var dash_state_pool: Array[State] = []
var interact_state_pool: Array[State] = []

func make_state(
		owner_entity: Entity,
		action: BufferedAction,
		input_layer_entry: InputLayerEntry
) -> State:	
	var state_info = action_to_info[action.action]
	
	if state_info.pool.size() > 0:
		var state: State = state_info.pool.pop_back()
		state.reset(owner_entity, action, input_layer_entry)
		return state
	
	return state_info.clazz.new(owner_entity, action, input_layer_entry)

func free_state(state: State) -> void:
	state_to_pool[state.state_type].push_back(state)