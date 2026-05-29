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

@onready var state_machine: Node = $StateMachine if has_node("StateMachine") else null

func update_direction(new_direction: Vector2) -> bool:
	if new_direction == Vector2.ZERO:
		return false

	var new_dir := new_direction

	if new_dir == cardinal_direction:
		return false

	cardinal_direction = new_dir
	direction_changed.emit(new_dir)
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