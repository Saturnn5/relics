class_name InputLayerEntry extends RefCounted

var owner: Object

# what this layer allows to be processed
var allowed_groups: Array[InputManager.InputGroup] = []
# what this layer prevents lower layers from processing
var consumed_groups: Array[InputManager.InputGroup] = []
# prevents all input from reaching lower layers
var blocks_lower_layers: bool = false

func _init(
	p_owner: Object
) -> void:
	owner = p_owner