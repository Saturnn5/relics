class_name Player extends CharacterBody2D

var cardinal_direction : Vector2 = Vector2.DOWN
var direction : Vector2 = Vector2.ZERO
var input_direction : Vector2 = Vector2.DOWN

@onready var state_machine : PlayerStateMachine = $StateMachine
@onready var attack_component : AttackComponent = $AttackComponent
@onready var movement_component : MovementComponent = $MovementComponent

signal direction_changed(new_direction: Vector2)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	PlayerManager.player = self
	state_machine.Initialize(self)
	
	var slash: AttackMove = create_slash_attack()
	var lunge: AttackMove = create_lunge_attack()
	var stomp: AttackMove = create_stomp_attack()
	attack_component.moves.append(slash)
	attack_component.moves.append(lunge)
	attack_component.moves.append(stomp)
	pass

func create_slash_attack() -> AttackMove:

	# gameplay effect
	var atk: Attack = Attack.new()
	atk.damage = 1.0

	# active phase
	var action: AttackAction = AttackAction.new(
		0.1, # foreswing
		0.15, # active frames
		0.25, # recovery
		atk,
		Vector2(0, 10), # hitbox offset
		Vector2(20, 10)   # hitbox size
	)

	# full move
	var move: AttackMove = AttackMove.new()

	move.add_action(action)

	return move

func create_lunge_attack() -> AttackMove:
	# gameplay effect
	var atk: Attack = Attack.new()
	atk.damage = 1.0

	# active phase
	var action: AttackAction = AttackAction.new(
		0.05,
		0.1,
		0.25,
		atk,
		Vector2(0, 10),
		Vector2(10, 10),		
		10.0,
		0.1,
		null,
		"foreswing"
	)

	# full move
	var move: AttackMove = AttackMove.new()

	move.add_action(action)

	return move

func create_stomp_attack() -> AttackMove:
	# gameplay effect
	var atk: Attack = Attack.new()
	atk.damage = 1.0

	# active phase
	var action: AttackAction = AttackAction.new(
		0.2,
		0.2,
		0.25,
		atk,
		Vector2(0, 0),
		Vector2(25, 25),		
		25.0,
		0.2,
		null,
		"foreswing"
	)

	# full move
	var move: AttackMove = AttackMove.new()

	move.add_action(action)

	return move

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	direction = Vector2(
		Input.get_action_strength("d") - Input.get_action_strength("a"),
		Input.get_action_strength("s") - Input.get_action_strength("w")
	).normalized()
	
	if direction != Vector2.ZERO:
		input_direction = direction
		
	SetDirection()
		
	pass


func _physics_process(_delta):
	velocity = movement_component.velocity
	move_and_slide()


func SetDirection() -> bool:
	if direction == Vector2.ZERO:
		return false
	
	var new_dir : Vector2 = cardinal_direction
	
	new_dir = direction

	if new_dir == cardinal_direction:
		return false;
	
	cardinal_direction = new_dir
	direction_changed.emit(new_dir)
	#sprite.scale.x = -1 if cardinal_direction == Vector2.LEFT else 1
	return true
