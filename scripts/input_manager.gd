extends Node

enum Layer {
	GAMEPLAY,
	INVENTORY,
	INTERACTION_MENU,
	BLOCKED
}

var current_layer: Layer = Layer.GAMEPLAY

func set_input_layer(layer: Layer) -> bool:
	if layer == null or layer == current_layer: return false
	
	current_layer = layer
	return true