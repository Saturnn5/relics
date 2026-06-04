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

@onready var movement_component : MovementComponent = get_node_or_null("MovementComponent")
@onready var state_machine : EntityStateMachine = get_node_or_null("StateMachine")
@onready var action_buffer : ActionBufferComponent = get_node_or_null("ActionBufferComponent")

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

func get_state_machine() -> Node:
	return $StateMachine if has_node("StateMachine") else null

func get_movement_component() -> Node:
	return $MovementComponent if has_node("MovementComponent") else null
