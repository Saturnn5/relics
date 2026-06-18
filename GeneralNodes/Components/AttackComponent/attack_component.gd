class_name AttackComponent extends AttackSource

signal attack_hit(victim : Entity, attack : Attack)

@export var hitbox_scene : PackedScene
@export var projectile_scene : PackedScene

var moves : Array[AttackMove] = []

var current_move : int = 0
var attacking : bool = false

@onready var owner_entity : Entity = $".."
@onready var movement_component : MovementComponent = $"../MovementComponent"
@onready var spawner : AttackSpawner = $AttackSpawner
@onready var executor : AttackExecutor = $AttackExecutor

func attack(
	direction : Vector2,
) -> void:
	if attacking or moves.is_empty():
		return
	
	attacking = true
	
	var move: AttackMove = moves[current_move]
	
	await executor.execute_move(
		move,
		get_current_attack_context(direction)
	)
	
	current_move += 1
	
	if current_move >= moves.size():
		current_move = 0
	
	attacking = false

func get_hitbox_scene() -> PackedScene:
	return hitbox_scene

func get_projectile_scene() -> PackedScene:
	return projectile_scene

func get_current_attack_context(
	direction : Vector2 = Vector2.DOWN
) -> AttackContextData:
	return AttackContextData.new(
			owner_entity,
			direction.normalized(),
			owner_entity.global_position
		)

func _on_hitbox_hit(
	entity : Entity,
	p_attack : Attack,
	context : AttackContextData
) -> void:
	attack_hit.emit(entity, attack)