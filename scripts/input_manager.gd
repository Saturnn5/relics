extends Node

enum InputLayer {
	GAMEPLAY,
	# used when a ui panel is open
	UI,
	# used when drag manager is currently holding an item
	INVENTORY,
	# used for the interaction menu
	INTERACTION_MENU,
	BLOCKED
}

enum InputGroup {
	MOVEMENT,
	COMBAT,
	INTERACTION,
	UI
}
	
var layer_stack: Array[InputLayerEntry] = []

var _gameplay_entry: InputLayerEntry

func _ready() -> void:
	_gameplay_entry = push_layer(
			InputLayer.GAMEPLAY,
			self
	)
	
	_gameplay_entry.allowed_groups = [
		InputGroup.MOVEMENT,
		InputGroup.COMBAT,
		InputGroup.INTERACTION,
		InputGroup.UI
	]

func push_layer(
		layer: InputLayer,
		p_owner: Object
) -> InputLayerEntry:
	var entry: InputLayerEntry = InputLayerEntry.new(layer, p_owner)
	layer_stack.append(entry)
	
	return entry

func remove_layer(entry: InputLayerEntry) -> void:
	layer_stack.erase(entry)

func get_active_layer() -> InputLayerEntry:
	if layer_stack.is_empty(): return null
	
	return layer_stack.back()

func can_process_input(group: InputGroup) -> bool:
	for i in range(layer_stack.size() -1, -1, -1):
		var entry: InputLayerEntry = layer_stack[i]
		
		# invalid owner cleanup
		if not is_instance_valid(entry.owner):
			layer_stack.remove_at(i)
			continue
		
		if entry.allowed_groups.has(group):
			return true
		
		if entry.consumed_groups.has(group) or entry.blocks_lower_layers:
			return false
	
	return false

func _process(_delta: float) -> void:
	print(layer_stack.back().layer)
