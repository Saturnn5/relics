class_name Entity extends CharacterBody2D

enum EntityType {
	PLAYER,
	ENEMY,
	INTERACTIVE,
}

@export var entity_type: EntityType
@export var entity_id: StringName

signal direction_changed(new_direction: Vector2)

signal died

var cardinal_direction: Vector2 = Vector2.DOWN
var direction: Vector2 = Vector2.ZERO

var is_dead: bool = false

@onready var movement_component: MovementComponent = get_movement_component()
@onready var state_machine: StateMachine = get_state_machine()
@onready var action_buffer: ActionBufferComponent = get_action_buffer()
@onready var attack_component: AttackComponent = get_attack_component()
@onready var inventory_component: InventoryComponent = get_inventory_component()
@onready var health_component: HealthComponent = get_health_component()
@onready var stats_component: StatsComponent = get_stats_component()
@onready var economy_component: EconomyComponent = get_economy_component()
@onready var interaction_component: InteractionComponent = get_interaction_component()

func _ready() -> void:
	if state_machine != null:
		state_machine.initialize(StateType.Type.IDLE)

func _physics_process(_delta):
	state_machine._physics_process(_delta)

	movement_component.update(_delta)

	movement_component.move(
			action_buffer.move_direction,
			_delta
	)

	velocity = movement_component.velocity
	move_and_slide()

func update_direction(new_direction: Vector2) -> bool:
	if new_direction == Vector2.ZERO:
		return false

	if new_direction == cardinal_direction:
		return false

	cardinal_direction = new_direction
	direction_changed.emit(new_direction)
	return true

func on_hit(_attack: Attack) -> void:
	pass

func interact(_source: Entity) -> void:
	pass

func die() -> void:
	if is_dead:
		return
	is_dead = true
	died.emit()
	queue_free()

func get_stats_component() -> StatsComponent:
	if stats_component == null:
		stats_component = get_node_or_null("StatsComponent")
	return stats_component

func get_economy_component() -> EconomyComponent:
	if economy_component == null:
		economy_component = get_node_or_null("EconomyComponent")
	return economy_component

func get_attack_component() -> AttackComponent:
	if attack_component == null:
		attack_component = get_node_or_null("AttackComponent")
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
	if movement_component == null:
		movement_component = get_node_or_null("MovementComponent")
	return movement_component

func get_state_machine() -> StateMachine:
	if state_machine == null:
		state_machine = get_node_or_null("StateMachine")
	return state_machine

func get_action_buffer() -> ActionBufferComponent:
	if action_buffer == null:
		action_buffer = get_node_or_null("ActionBufferComponent")
	return action_buffer

func get_interaction_component() -> InteractionComponent:
	if interaction_component == null:
		interaction_component = get_node_or_null("InteractionComponent")
	return interaction_component