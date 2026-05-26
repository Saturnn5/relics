class_name Enemy extends CharacterBody2D

signal direction_changed(new_direction : Vector2)
#signal enemy_damaged()

@export var hp : float = 5.0

var cardinal_direction : Vector2 = Vector2.DOWN
var direction : Vector2 = Vector2.ZERO
var player : Player
var invulnerable : bool = false

#@onready var hit_box : HitBox = $HitBox
@onready var state_machine : EnemyStateMachine = $EnemyStateMachine

func _ready() -> void:
	state_machine.initialize(self)
	player = PlayerManager.player
	pass

func _process(_delta: float) -> void:
	pass

func _physics_process(_delta : float):
	move_and_slide()

func set_direction(new_direction : Vector2) -> bool:
	direction = new_direction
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
