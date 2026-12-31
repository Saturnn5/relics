class_name ControllerComponent extends EntityComponent

var action_buffer: ActionBufferComponent

func _init(
		p_owner: Entity
) -> void:
	super(p_owner)

static func get_dependencies() -> Array[GDScript]:
	return [ActionBufferComponent]

func setup(dependencies: Array[Component]) -> void:
	action_buffer = dependencies[0]
# returns whether the input event was handled
func process_input(_event: InputEvent) -> bool:
	return false