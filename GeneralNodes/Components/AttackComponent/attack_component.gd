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
	if action.movement:
		if action.movement.lock_movement:
			movement_component.lock_movement()
		# foreswing dash check
		if action.movement.dash_phase == AttackDashData.DashPhase.FORESWING:
			start_dash(action.movement)
			
	
	# foreswing
	await get_tree().create_timer(action.timing.foreswing).timeout
	
	# create hitbox
	var hitbox : HittingBox = hitbox_scene.instantiate()
	add_child(hitbox)
	
	hitbox.initialize(
		action.hitbox.attack,
		action.hitbox.offset,
		action.hitbox.shape_data,
		player_direction.normalized()
	)
	
	# active time
	if action.movement:
		if action.movement.dash_phase == AttackDashData.DashPhase.ACTIVE:
			start_dash(action.movement)
	
	await get_tree().create_timer(action.timing.active_time).timeout
	
	if hitbox:
		hitbox.queue_free()
	
	# backswing
	if action.movement:
		if action.movement.dash_phase == AttackDashData.DashPhase.BACKSWING:
			start_dash(action.movement)
	
	await get_tree().create_timer(action.timing.backswing).timeout
	
	movement_component.unlock_movement()

func start_dash(movement : AttackDashData) -> void:
	if movement.dash_distance <= 0:
		return

	player.movement_component.dash_to(
		player_direction.normalized(),
		movement.dash_distance,
		movement.dash_duration,
		movement.dash_curve
	)
