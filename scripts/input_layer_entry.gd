class_name InputLayerEntry extends RefCounted

var layer: InputManager.InputLayer
var owner: Object

func _init(
	p_layer: InputManager.InputLayer,
	p_owner: Object
) -> void:
	layer = p_layer
	owner = p_owner