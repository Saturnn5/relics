class_name Entity extends CharacterBody2D

var components: Dictionary[GDScript, Component]

var processed_components: Array[EntityComponent]
var input_components: Array[ControllerComponent]

func _init() -> void:
	components = {}
	processed_components = []
	input_components = []

func register(component: Component) -> void:
	components[component.get_script()] = component

func register_for_process(component: EntityComponent) -> void:
	if component != null:
		processed_components.append(component)

func register_for_input(component: ControllerComponent) -> void:
	if component != null:
		input_components.append(component)

func _process(delta):
	for component in processed_components:
		component.process_component(delta)

func _physics_process(delta):
	# movement component is responsible for calculating velocity
	# entity moves with the velocity
	velocity = get_component(MovementComponent).find_velocity(delta)
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	for component in input_components:
		if component.process_input(event):
			get_viewport().set_input_as_handled()
			return

func get_stats_resource() -> EntityStats:
	return null

func get_sprite() -> Texture2D:
	return null

func get_attacks() -> Array[AttackMove]:
	return []

func get_component(script: GDScript) -> Component:
	if components.has(script):
		return components[script]
	return null