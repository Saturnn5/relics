class_name State_Attack extends State

@export_range(1,20,0.5) var decelerate_speed : float = 5.0

@onready var idle : State = $"../Idle"
@onready var walk : State = $"../Walk"
@onready var hurt_box : HurtBox = $"../../Interactions/HurtBox"

var attacking : bool = false
var timerMax : float = 0.5
var timer : float = 0.0

# What happens when the state is entered
func Enter() -> void:
	hurt_box.initialize(InitAttack())
	BeginAttack()
	pass

func InitAttack() -> Attack:
	var atk_out : Attack = Attack.new()
	atk_out.damage = 1
	return atk_out

# What happens when the state is exited
func Exit() -> void:
	pass

# Happens during the _process update in current state
func Process(_delta : float) -> State:
	# gradually decelerates the player as they begin attacking.
	player.velocity -= player.velocity * decelerate_speed * _delta
	
	timer -= _delta
	if timer <= 0.0:
		EndAttack()
	
	if attacking == false:
		if player.direction == Vector2.ZERO:
			return idle
		else:
			return walk
	
	return null
	
# Phsics process update in current state
func Physics(_delta : float) -> State:
	return null
	
# Input events in current state 
func HandleInput(_event : InputEvent) -> State:
	if _event.is_action_pressed("lmb"):
		BeginAttack()
	return null

func BeginAttack() -> void:
	attacking = true
	timer = 0.5
	
	await get_tree().create_timer(0.1).timeout
	
	hurt_box.monitoring = true

func EndAttack() -> void:
	attacking = false
	
	hurt_box.monitoring = false
