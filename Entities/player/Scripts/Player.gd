class_name Player extends Entity

var input_direction : Vector2 = Vector2.DOWN

@onready var attack_component : AttackComponent = $AttackComponent

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	PlayerManager.player = self
	state_machine.initialize(StateType.Type.IDLE)
	
	var slash : AttackMove = create_slash_attack()
	#add_shockwave_to_slash(slash.actions[0])
	
	var lunge : AttackMove = create_lunge_attack()
	
	var stomp : AttackMove = create_stomp_attack()
	
	attack_component.moves.append(slash)
	attack_component.moves.append(lunge)
	attack_component.moves.append(stomp)

func create_slash_attack() -> AttackMove:
	# gameplay effect
	var atk : Attack = Attack.new()
	atk.damage = 1.0

	# timing
	var timing : AttackTimingData = AttackTimingData.new()
	timing.foreswing = 0.1
	timing.active_time = 0.15
	timing.backswing = 0.25

	# hitbox
	var hitbox : AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = timing.active_time
	hitbox.offset = Vector2(0, 10)
	hitbox.shape_data = RectHitboxShapeData.new(Vector2(20, 10))

	# action
	var action : AttackAction = AttackAction.new(
		timing, hitbox
	)

	# move
	var move : AttackMove = AttackMove.new()
	move.add_action(action)

	return move

func add_shockwave_to_slash(action: AttackAction) -> void:
	var spawn := AttackSpawnData.new()
	spawn.attack_move = create_shockwave()
	spawn.offset = Vector2(0, 10)

	action.spawned_attacks.append(spawn)

func create_shockwave() -> AttackMove:
	var atk := Attack.new()
	atk.damage = 1

	var timing := AttackTimingData.new()
	timing.active_time = 0.2

	var hitbox := AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = 0.2
	hitbox.shape_data = RectHitboxShapeData.new(Vector2(20, 40))

	var action := AttackAction.new(timing, hitbox)

	var move := AttackMove.new()
	move.add_action(action)

	return move

func create_lunge_attack() -> AttackMove:
	# gameplay effect
	var atk : Attack = Attack.new()
	atk.damage = 1.0

	# timing
	var timing : AttackTimingData = AttackTimingData.new()
	timing.foreswing = 0.05
	timing.active_time = 0.1
	timing.backswing = 0.25

	# hitbox
	var hitbox : AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = timing.active_time
	hitbox.offset = Vector2(0, 10)
	hitbox.shape_data = RectHitboxShapeData.new(Vector2(15, 15))

	# movement
	var movement : AttackDashData = AttackDashData.new()
	movement.dash_phase = AttackDashData.DashPhase.FORESWING
	movement.dash_distance = 10.0
	movement.dash_duration = 0.1

	# action
	var action : AttackAction = AttackAction.new(
		timing, hitbox, movement
	)

	# move
	var move : AttackMove = AttackMove.new()
	move.add_action(action)

	return move


func create_stomp_attack() -> AttackMove:

	# gameplay effect
	var atk : Attack = Attack.new()
	atk.damage = 1.0

	# timing
	var timing : AttackTimingData = AttackTimingData.new()
	timing.foreswing = 0.2
	timing.active_time = 0.2
	timing.backswing = 0.25

	# hitbox
	var hitbox : AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = timing.active_time
	hitbox.offset = Vector2.ZERO
	hitbox.shape_data = CircleHitboxShapeData.new(25)

	# movement
	var movement : AttackDashData = AttackDashData.new()
	movement.dash_phase = AttackDashData.DashPhase.FORESWING
	movement.dash_distance = 25.0
	movement.dash_duration = 0.2

	# action
	var action : AttackAction = AttackAction.new(
		timing, hitbox, movement
	)

	# move
	var move : AttackMove = AttackMove.new()
	move.add_action(action)

	return move

func create_shoot_attack() -> AttackMove:

	# gameplay effect
	var atk : Attack = Attack.new()
	atk.damage = 1.0

	# timing
	var timing : AttackTimingData = AttackTimingData.new()
	timing.foreswing = 0.15
	timing.active_time = 0.1
	timing.backswing = 0.15

	# hitbox
	var hitbox : AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = 2
	hitbox.offset = Vector2(0, 10)
	hitbox.shape_data = RectHitboxShapeData.new(Vector2(10, 10))
	hitbox.is_projectile = true

	# action
	var action : AttackAction = AttackAction.new(
		timing, hitbox
	)
	
	var move_dat : AttackMovementData = AttackMovementData.new()
	move_dat.movement_type = AttackMovementData.MovementType.LINEAR
	move_dat.speed = 200.0
	move_dat.duration = 1.0
	
	action.movement = move_dat

	# move
	var move : AttackMove = AttackMove.new()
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


#func _physics_process(_delta):
#	velocity = movement_component.velocity
#	move_and_slide()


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
