class_name AttackComboSystem extends Node

var combo : int
var moves : Array[AttackMove] = []

@onready var attack_component : AttackComponent = $".."

func _ready() -> void:
	attack_component.attack_hit.connect(
		_on_attack_hit
	)
	
	combo = 0

func verify_combo() -> void:
	if combo >= moves.size():
		combo = 0

func get_move_and_step() -> AttackMove:
	verify_combo()
	
	var out : AttackMove = moves[combo]
	#advance()
	
	return out

func get_move() -> AttackMove:
	verify_combo()
	
	return moves[combo]

func advance() -> void:
	combo += 1
	
	verify_combo()

func reset() -> void:
	combo = 0

func get_next_chain() -> AttackChainData:
	return AttackChainData.new()

func _on_attack_hit(
	_victim : Entity,
	_attack : Attack,
	context : AttackContextData
) -> void:
	if !context.chain.combo_awarded:
		combo += 1
		context.chain.combo_awarded = true
