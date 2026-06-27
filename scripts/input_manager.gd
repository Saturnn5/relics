extends Node

enum Layer {
	UI,
	GAMEPLAY,
	BLOCKED
}

var current_layer : Layer = Layer.GAMEPLAY