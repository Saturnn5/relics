class_name Slime extends Entity

@onready var attack_component : AttackComponent = $AttackComponent

func _ready() -> void:
	state_machine.initialize(StateType.Type.IDLE)

	var stomp: AttackMove = create_stomp_attack()
	attack_component.combo.moves.append(stomp)

func create_stomp_attack() -> AttackMove:
	var atk : Attack = Attack.new()
	atk.damage = 1.0

	# timing
	var timing : AttackTimingData = AttackTimingData.new()
	timing.foreswing = 0.2
	timing.active_time = 0.2
	timing.backswing = 0.5

	# hitbox
	var hitbox : AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = timing.active_time
	hitbox.offset = Vector2.ZERO
	hitbox.shape_data = CircleHitboxShapeData.new(12)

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
