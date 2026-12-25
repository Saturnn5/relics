class_name Entity extends CharacterBody2D

var movement_component: MovementComponent
var action_buffer: ActionBufferComponent
var attack_component: AttackComponent
@onready var inventory_component: InventoryComponent = get_inventory_component()
@onready var health_component: HealthComponent = get_health_component()
@onready var stats_component: StatsComponent = get_stats_component()
@onready var economy_component: EconomyComponent = get_economy_component()
var interaction_component: InteractionComponent
var interactable_component: InteractableComponent

func _process(_delta):
	if action_buffer == null: return
	action_buffer.process()

func _physics_process(_delta):
	# movement component is responsible for calculating velocity
	# entity moves with the velocity
	velocity = movement_component.update(_delta)
	move_and_slide()

func get_stats_component() -> StatsComponent:
	if stats_component == null:
		stats_component = get_node_or_null("StatsComponent")
	return stats_component

func get_economy_component() -> EconomyComponent:
	if economy_component == null:
		economy_component = get_node_or_null("EconomyComponent")
	return economy_component

func get_attack_component() -> AttackComponent:
	return attack_component

func get_inventory_component() -> InventoryComponent:
	if inventory_component == null:
		inventory_component = get_node_or_null("InventoryComponent")
	return inventory_component

func get_health_component() -> HealthComponent:
	if health_component == null:
		health_component = get_node_or_null("HealthComponent")
	return health_component

func get_movement_component() -> MovementComponent:
	return movement_component

func get_action_buffer() -> ActionBufferComponent:
	return action_buffer

func get_interaction_component() -> InteractionComponent:
	return interaction_component

func get_interactable_component() -> InteractableComponent:
	return interactable_component
