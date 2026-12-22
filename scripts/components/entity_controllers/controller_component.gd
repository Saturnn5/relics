class_name ControllerComponent extends EntityComponent

var action_buffer: ActionBufferComponent

func _init(
		p_owner: Entity,
		p_action_buffer: ActionBufferComponent
) -> void:
	super(p_owner)
	action_buffer = p_action_buffer