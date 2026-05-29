class_name AttackComponent extends Node

@export var hitbox_scene : PackedScene
@export var projectile_scene : PackedScene

var moves : Array[AttackMove] = []

var current_move : int = 0
var attacking : bool = false
var owner_direction : Vector2

@onready var owner_entity : Entity = $".."
@onready var movement_component : MovementComponent = $"../MovementComponent"
@onready var attack_spawner : AttackSpawnSystem = $AttackSpawnSystem

func _ready() -> void:
	owner_entity.direction_changed.connect(update_direction)
	pass

func update_direction(new_dir : Vector2) -> void:
	owner_direction = new_dir

func attack() -> void:
	if attacking or moves.is_empty(): return
	
	attacking = true
	var move: AttackMove = moves[current_move]
	await execute_move(move)
	current_move += 1
	
	if current_move >= moves.size():
		current_move = 0
	
	attacking = false

func execute_move(move : AttackMove) -> void:
	for action in move.actions:
		await execute_action(action)

func execute_action(action : AttackAction) -> void:
	if action.dash:
		if action.dash.lock_movement:
			movement_component.lock_movement()
		# foreswing dash check
		if action.dash.dash_phase == AttackDashData.DashPhase.FORESWING:
			start_dash(action.dash)
			
	
	# foreswing
	await get_tree().create_timer(action.timing.foreswing).timeout
	
	# create hitbox
	attack_spawner.spawn_hitbox(action)
	
	# active time
	if action.dash:
		if action.dash.dash_phase == AttackDashData.DashPhase.ACTIVE:
			start_dash(action.dash)
	
	await get_tree().create_timer(action.timing.active_time).timeout
	
	# backswing
	if action.dash:
		if action.dash.dash_phase == AttackDashData.DashPhase.BACKSWING:
			start_dash(action.dash)
	
	await get_tree().create_timer(action.timing.backswing).timeout
	
	movement_component.unlock_movement()

func start_dash(movement : AttackDashData) -> void:
	if movement.dash_distance <= 0:
		return

	owner_entity.movement_component.attack_dash(
		owner_direction.normalized(),
		movement.dash_distance,
		movement.dash_duration,
		movement.dash_curve
	)

func get_hitbox_scene() -> PackedScene:
	return hitbox_scene

func get_projectile_scene() -> PackedScene:
	return projectile_scene

func get_owner_direction_normalized() -> Vector2:
	return owner_direction.normalized()
