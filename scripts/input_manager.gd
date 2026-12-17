extends Node

enum InputLayer {
	GAMEPLAY,
	INVENTORY,
	INTERACTION_MENU,
	BLOCKED
}
	
var layer_stack: Array[InputLayerEntry] = []

func push_layer(
		layer: InputLayer,
		p_owner: Object
) -> InputLayerEntry:
	var entry: InputLayerEntry = InputLayerEntry.new(layer, p_owner)
	layer_stack.append(entry)
	
	return entry

func remove_layer(entry: InputLayerEntry) -> void:
	layer_stack.erase(entry)

func get_active_layer() -> InputLayer:
	if layer_stack.is_empty(): return InputLayer.GAMEPLAY
	
	return layer_stack.back().layer

func is_layer_active(layer: InputLayer) -> bool:
	return get_active_layer() == layer
