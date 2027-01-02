class_name AttackComponent extends EntityComponent

signal attack_ended
signal hitbox_hit(victim: Entity, attack: Attack)
signal chain_ended

var attacking: bool

var player_damage: float

var combo: AttackComboSystem
var executor: AttackExecutorSystem

var movement_component: MovementComponent
var stats_component: StatsComponent

func _init(p_owner: Entity) -> void:
	super(p_owner)

	attacking = false
	player_damage = 0

static func get_dependencies() -> Array[GDScript]:
	return [StatsComponent, MovementComponent]

func setup(dependencies: Array[Component]) -> void:
	stats_component = dependencies[0]
	movement_component = dependencies[1]
	
	combo = AttackComboSystem.new(self)
	combo.moves.append(owner_entity.get_attacks()[0])
	executor = AttackExecutorSystem.new(self, movement_component)

	stats_component.on_stats_changed.connect(_on_stats_refreshed)
	_on_stats_refreshed()

func attack(
		direction: Vector2,
) -> void:
	if attacking: return
	attacking = true
	movement_component.set_attacking()

	var move: AttackMove = combo.get_move_and_step()
	if move == null:
		attacking = false
		return

	# hitbox damage is a multiplier, so multiply by player damage
	for action in move.actions:
		action.hitbox.attack.damage *= player_damage

	await executor.execute_move(
			move,
			get_current_attack_context(direction)
	)

	attacking = false
	movement_component.unset_attacking()
	attack_ended.emit()

func get_current_attack_context(
		direction: Vector2=Vector2.DOWN,
) -> AttackContextData:
	var spawn_context: AttackContextData = AttackContextData.new(
			owner_entity,
			direction.normalized(),
			owner_entity.global_position
	)
	spawn_context.chain = combo.get_next_chain()

	return spawn_context

func _on_hitbox_hit(
		entity: Entity,
		p_attack: Attack,
		context: AttackContextData
) -> void:
	hitbox_hit.emit(entity, p_attack, context)

func _on_chain_ended(
		context: AttackContextData
) -> void:
	chain_ended.emit(context)

func _on_stats_refreshed() -> void:
	player_damage = stats_component.get_melee_damage()
