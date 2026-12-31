class_name PlayerControllerComponent extends ControllerComponent

var previous_direction: Vector2

func _init(
		p_owner: Entity
) -> void:
	super(p_owner)
	owner_entity.register_for_process(self)
	
	previous_direction = Vector2.ZERO

static func get_dependencies() -> Array[GDScript]:
	return super()

func setup(dependencies: Array[Component]) -> void:
	super(dependencies)

func process_component(_delta: float) -> void:
	var direction: Vector2
	
	if InputManager.can_process_input(InputManager.InputGroup.MOVEMENT):
		direction = Input.get_vector(
				"move left",
				"move right",
				"move up",
				"move down"
		)
	else:
		direction = Vector2.ZERO
	if direction != previous_direction:
		action_buffer.push(
				Action.Type.MOVE,
				direction
		)
		previous_direction = direction

func process_input(event: InputEvent) -> bool:
	if event.is_action_pressed("lmb"):
		if InputManager.can_process_input(
				InputManager.InputGroup.COMBAT
		):
			action_buffer.push(
					Action.Type.ATTACK,
					(owner_entity.get_global_mouse_position()).normalized()
			)
			return true
	elif event.is_action_pressed("dash"):
		if InputManager.can_process_input(
				InputManager.InputGroup.MOVEMENT
		):
			action_buffer.push(
					Action.Type.DASH,
					Input.get_vector(
							"move left",
							"move right",
							"move up",
							"move down"
					)
			)
			return true
	elif event.is_action_pressed('interact'):
		if InputManager.can_process_input(
				InputManager.InputGroup.INTERACTION
		):
			action_buffer.push(Action.Type.INTERACT)
			return true
	return false