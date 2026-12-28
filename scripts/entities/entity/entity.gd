class_name Entity extends CharacterBody2D

var movement_component: MovementComponent
var action_buffer: ActionBufferComponent
var attack_component: AttackComponent
var inventory_component: InventoryComponent
var health_component: HealthComponent
var stats_component: StatsComponent
var economy_component: EconomyComponent
var interaction_component: InteractionComponent
var interactable_component: InteractableComponent
var hurtbox_component: HurtboxComponent

var processed_components: Array[EntityComponent]
var input_components: Array[ControllerComponent]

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
	velocity = movement_component.find_velocity(delta)
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	for component in input_components:
		if component.process_input(event):
			get_viewport().set_input_as_handled()
			return

func get_stats_component() -> StatsComponent:
	return stats_component

func get_economy_component() -> EconomyComponent:
	return economy_component

func get_attack_component() -> AttackComponent:
	return attack_component

func get_inventory_component() -> InventoryComponent:
	return inventory_component

func get_health_component() -> HealthComponent:
	return health_component

func get_movement_component() -> MovementComponent:
	return movement_component

func get_action_buffer() -> ActionBufferComponent:
	return action_buffer

func get_interaction_component() -> InteractionComponent:
	return interaction_component

func get_interactable_component() -> InteractableComponent:
	return interactable_component

func get_hurtbox_component() -> HurtboxComponent:
	return hurtbox_component
