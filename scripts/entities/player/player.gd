class_name Player extends Entity

func _ready() -> void:	
	#attack_component = AttackComponent.new(self)
	#action_buffer = ActionBufferComponent.new(self, true)
	#movement_component = MovementComponent.new(self)
	#
	#interactable_component = InteractableComponent.new([])
	#var interaction_area: InteractionArea = InteractionArea.new(interactable_component, stats_component.get_interaction_range())
	#interactable_component.set_interaction_area(interaction_area)
	#interaction_component = InteractionComponent.new(self, interaction_area)

	#var split: AttackMove = create_triple_shot()
	##add_bomb_chain(slash.actions[0])
	##add_shockwave_to(slash.actions[0])

	#var lunge: AttackMove = create_lunge_attack()
	##add_delayed_explosion(lunge.actions[0])

	#var stomp: AttackMove = create_stomp_attack()
	##add_triple_shockwave(stomp.actions[0])

	#await get_tree().process_frame
	#attack_component.combo.moves.append(split)
	#attack_component.combo.moves.append(lunge)
	#attack_component.combo.moves.append(stomp)
	pass

func get_stats_resource() -> EntityStats:
	return preload("res://data/stats/player_stats.tres")

func get_sprite() -> Texture2D:
	return preload("res://data/sprites/nator_temp.png")

func create_slash_attack() -> AttackMove:
	# gameplay effect
	var atk: Attack = Attack.new()
	atk.damage = 1.0

	# timing
	var timing: AttackTimingData = AttackTimingData.new()
	timing.foreswing = 0.1
	timing.active_time = 0.15
	timing.backswing = 0.25

	# hitbox
	var hitbox: AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = timing.active_time
	hitbox.offset = Vector2(0, 10)
	hitbox.shape_data = RectHitboxShapeData.new(Vector2(20, 10))

	# action
	var action: AttackAction = AttackAction.new(
			timing, hitbox
	)

	# move
	var move: AttackMove = AttackMove.new()
	move.add_action(action)

	return move

func create_lunge_attack() -> AttackMove:
	# gameplay effect
	var atk: Attack = Attack.new()
	atk.damage = 1.0

	# timing
	var timing: AttackTimingData = AttackTimingData.new()
	timing.foreswing = 0.05
	timing.active_time = 0.1
	timing.backswing = 0.25

	# hitbox
	var hitbox: AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = timing.active_time
	hitbox.offset = Vector2(0, 10)
	hitbox.shape_data = RectHitboxShapeData.new(Vector2(15, 15))

	# movement
	var movement: AttackDashData = AttackDashData.new()
	movement.dash_phase = AttackDashData.DashPhase.FORESWING
	movement.dash_distance = 10.0
	movement.dash_duration = 0.1

	# action
	var action: AttackAction = AttackAction.new(
			timing, hitbox, movement
	)

	# move
	var move: AttackMove = AttackMove.new()
	move.add_action(action)

	return move

func create_stomp_attack() -> AttackMove:
	# gameplay effect
	var atk: Attack = Attack.new()
	atk.damage = 1.0

	# timing
	var timing: AttackTimingData = AttackTimingData.new()
	timing.foreswing = 0.2
	timing.active_time = 0.2
	timing.backswing = 0.25

	# hitbox
	var hitbox: AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = timing.active_time
	hitbox.offset = Vector2.ZERO
	hitbox.shape_data = CircleHitboxShapeData.new(25)
	hitbox.spawn_anchor = AttackHitboxData.SpawnAnchor.INITIATOR

	# movement
	var movement: AttackDashData = AttackDashData.new()
	movement.dash_phase = AttackDashData.DashPhase.FORESWING
	movement.dash_distance = 25.0
	movement.dash_duration = 0.2

	# action
	var action: AttackAction = AttackAction.new(
			timing, hitbox, movement
	)

	# move
	var move: AttackMove = AttackMove.new()
	move.add_action(action)

	return move

func create_shoot_attack() -> AttackMove:
	# gameplay effect
	var atk: Attack = Attack.new()
	atk.damage = 1.0

	# timing
	var timing: AttackTimingData = AttackTimingData.new()
	timing.active_time = 0.1

	# hitbox
	var hitbox: AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = 2
	hitbox.offset = Vector2(0, 10)
	hitbox.shape_data = RectHitboxShapeData.new(Vector2(10, 10))
	hitbox.is_projectile = true

	# action
	var action: AttackAction = AttackAction.new(
			timing, hitbox
	)

	var move_dat: AttackMovementData = AttackMovementData.new()
	move_dat.movement_type = AttackMovementData.MovementType.LINEAR
	move_dat.speed = 100
	move_dat.duration = 1.0

	action.movement = move_dat

	# move
	var move: AttackMove = AttackMove.new()
	move.add_action(action)

	return move

func add_shockwave_to(action: AttackAction) -> void:
	var spawn: AttackSpawnData = AttackSpawnData.new()
	spawn.attack_move = create_shockwave()
	spawn.offset = Vector2(0, 10)

	action.spawned_attacks.append(spawn)

func create_shockwave() -> AttackMove:
	var atk: Attack = Attack.new()
	atk.damage = 1

	var timing: AttackTimingData = AttackTimingData.new()
	timing.active_time = 0.2

	var hitbox: AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = 0.2
	hitbox.shape_data = RectHitboxShapeData.new(Vector2(20, 40))

	var action: AttackAction = AttackAction.new(timing, hitbox)

	var move: AttackMove = AttackMove.new()
	move.add_action(action)

	return move

func add_delayed_explosion(action: AttackAction) -> void:
	var spawn: AttackSpawnData = AttackSpawnData.new()
	spawn.attack_move = create_explosion()
	spawn.delay = 0.5
	spawn.offset = Vector2.ZERO

	action.spawned_attacks.append(spawn)

func create_explosion() -> AttackMove:
	var atk: Attack = Attack.new()
	atk.damage = 3

	var timing: AttackTimingData = AttackTimingData.new()
	timing.active_time = 0.1

	var hitbox: AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = 0.1
	hitbox.shape_data = CircleHitboxShapeData.new(50)

	var action: AttackAction = AttackAction.new(timing, hitbox)

	var move: AttackMove = AttackMove.new()
	move.add_action(action)

	return move

func add_triple_shockwave(action: AttackAction) -> void:
	var offsets: Array[Vector2] = [
		Vector2(-20, 10),
		Vector2(0, 10),
		Vector2(20, 10)
	]

	for offset in offsets:
		var spawn: AttackSpawnData = AttackSpawnData.new()
		spawn.attack_move = create_shockwave()
		spawn.offset = offset

		action.spawned_attacks.append(spawn)

func add_bomb_chain(action: AttackAction) -> void:
	var spawn: AttackSpawnData = AttackSpawnData.new()
	spawn.attack_move = create_explosion_with_fragments()

	action.spawned_attacks.append(spawn)

func create_explosion_with_fragments() -> AttackMove:
	var atk: Attack = Attack.new()
	atk.damage = 2

	var timing: AttackTimingData = AttackTimingData.new()
	timing.active_time = 0.1

	var hitbox: AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = 0.1
	hitbox.shape_data = CircleHitboxShapeData.new(40)

	var action: AttackAction = AttackAction.new(timing, hitbox)

	# attach fragments here
	for i in range(8):
		var spawn: AttackSpawnData = AttackSpawnData.new()
		spawn.attack_move = create_fragment()
		spawn.offset = Vector2.ZERO

		action.spawned_attacks.append(spawn)

	var move: AttackMove = AttackMove.new()
	move.add_action(action)

	return move

func create_fragment() -> AttackMove:
	var atk: Attack = Attack.new()
	atk.damage = 1

	var timing: AttackTimingData = AttackTimingData.new()
	timing.active_time = 0.05

	var hitbox: AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = 0.05
	hitbox.shape_data = RectHitboxShapeData.new(Vector2(8, 8))
	hitbox.is_projectile = true

	var action: AttackAction = AttackAction.new(timing, hitbox)

	var move_dat: AttackMovementData = AttackMovementData.new()
	move_dat.movement_type = AttackMovementData.MovementType.LINEAR
	move_dat.speed = 200.0
	move_dat.duration = 1.0

	action.movement = move_dat

	var move: AttackMove = AttackMove.new()
	move.add_action(action)

	return move

func create_triple_shot() -> AttackMove:
	var atk: Attack = Attack.new()
	atk.damage = 1

	var timing: AttackTimingData = AttackTimingData.new()
	timing.active_time = 0.1

	var hitbox: AttackHitboxData = AttackHitboxData.new()
	hitbox.attack = atk
	hitbox.lifespan = 0.5
	hitbox.shape_data = RectHitboxShapeData.new(Vector2(8, 8))
	hitbox.is_projectile = true
	hitbox.follow_mode = AttackHitboxData.FollowMode.NONE

	var action: AttackAction = AttackAction.new(timing, hitbox)

	var move_dat: AttackMovementData = AttackMovementData.new()
	move_dat.movement_type = AttackMovementData.MovementType.LINEAR
	move_dat.speed = 100.0
	move_dat.duration = 0.5

	action.movement = move_dat

	for angle in [-20.0, 0.0, 20.0]:
		var spawn: AttackSpawnData = AttackSpawnData.new()
		spawn.attack_move = create_shoot_attack()
		spawn.angle_offset_degrees = angle
		spawn.direction_type = AttackSpawnData.DirectionType.ROTATED
		spawn.trigger = AttackSpawnData.SpawnTrigger.ON_EXPIRE

		action.spawned_attacks.append(spawn)

	var move: AttackMove = AttackMove.new()
	move.add_action(action)

	return move
