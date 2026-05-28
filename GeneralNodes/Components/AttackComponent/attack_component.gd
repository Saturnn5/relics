class_name AttackComponent extends Node

@export var hitbox_scene : PackedScene

var moves : Array[AttackCombo] = []

var current_move : int = 0
var attacking : bool = false
var player_direction : Vector2

@onready var player : Player = $".."

func _ready() -> void:
	player.direction_changed.connect(update_direction)
	pass

func update_direction(new_dir : Vector2) -> void:
	player_direction = new_dir

func attack() -> void:
	if attacking or moves.is_empty(): return
	
	attacking = true
	var move: AttackCombo = moves[current_move]
	await execute_move(move)
	current_move += 1
	
	if current_move >= moves.size():
		current_move = 0
	
	attacking = false

func execute_move(move : AttackCombo) -> void:
	for action in move.actions:
		await execute_action(action)

func execute_action(action : AttackAction) -> void:
	# foreswing
	await get_tree().create_timer(action.foreswing).timeout
	
	# create hitbox
	var hitbox : HittingBox = hitbox_scene.instantiate()
	add_child(hitbox)
	
	hitbox.initialize(action.attack, action.hitbox_size, action.hitbox_offset, player_direction.normalized())
	
	# active time
	await get_tree().create_timer(action.active_time).timeout
	
	hitbox.queue_free()
	
	# backswing
	await get_tree().create_timer(action.backswing).timeout
	
