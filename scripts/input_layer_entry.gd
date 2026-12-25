class_name InputLayerEntry extends RefCounted

var owner: Object

# what this layer allows to be processed
var allowed_groups: Array[InputManager.InputGroup] = []
# what this layer prevents lower layers from processing
var consumed_groups: Array[InputManager.InputGroup] = []
# prevents all input from reaching lower layers
var blocks_lower_layers: bool = false

func _init(
	p_owner: Object,
	p_allowed_groups: Array[InputManager.InputGroup] = [],
	p_consumed_groups: Array[InputManager.InputGroup] = [],
	p_blocks_lower_layers: bool = false
) -> void:
	owner = p_owner
	allowed_groups = p_allowed_groups
	consumed_groups = p_consumed_groups
	blocks_lower_layers = p_blocks_lower_layers