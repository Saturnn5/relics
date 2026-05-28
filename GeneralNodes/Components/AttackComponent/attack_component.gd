class_name AttackComponent extends Node

@export var hitbox_scene : PackedScene

var moves : Array[AttackMove] = []

var current_move : int = 0
var attacking : bool = false
var player_direction : Vector2

@onready var player : Player = $".."
@onready var movement_component : MovementComponent = $"../MovementComponent"

func _ready() -> void:
	player.direction_changed.connect(update_direction)
	pass

func update_direction(new_dir : Vector2) -> void:
	player_direction = new_dir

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
	if action.lock_movement:
		movement_component.lock_movement()
	
	# foreswing
	if action.dash_starts_on == "foreswing":
		start_dash(action)
	
	await get_tree().create_timer(action.foreswing).timeout
	
	# create hitbox
	var hitbox : HittingBox = hitbox_scene.instantiate()
	add_child(hitbox)
	
	hitbox.initialize(action.attack, action.hitbox_size, action.hitbox_offset, player_direction.normalized())
	
	# active time
	if action.dash_starts_on == "active":
		start_dash(action)
	
	await get_tree().create_timer(action.active_time).timeout
	
	hitbox.queue_free()
	
	# backswing
	if action.dash_starts_on == "backswing":
		start_dash(action)
	
	await get_tree().create_timer(action.backswing).timeout
	
	movement_component.unlock_movement()

func start_dash(action : AttackAction) -> void:
	if action.dash_distance <= 0:
		return

	player.movement_component.dash_to(
		player_direction.normalized(),
		action.dash_distance,
		action.dash_duration,
		action.dash_curve
	)
