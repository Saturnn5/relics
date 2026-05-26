class_name AttackComponent extends Node

@export var hurtbox_scene : PackedScene

var moves : Array[AttackMove] = []

var current_move : int = 0
var attacking : bool = false

func attack():
	if attacking or moves.is_empty(): return
	
	attacking = true
	var move = moves[current_move]
	await execute_move(move)
	current_move += 1
	
	if current_move >= moves.size():
		current_move = 0
	
	attacking = false

func execute_move(move : AttackMove):
	for action in move.actions:
		await execute_action(action)

func execute_action(action : AttackAction):
	# foreswing
	await get_tree().create_timer(action.foreswing).timeout
	
	# create hitbox
	var hurtbox : HurtBox = hurtbox_scene.instantiate()
	add_child(hurtbox)
	
	hurtbox.initialize(action.attack, action.hitbox_size, action.hitbox_offset)
	
	# active time
	await get_tree().create_timer(action.active_time).timeout
	
	# backswing
	await get_tree().create_timer(action.backswing).timeout
	
