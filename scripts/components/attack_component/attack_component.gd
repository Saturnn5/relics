class_name AttackComponent extends AttackSource

signal attack_ended
signal hitbox_hit(victim: Entity, attack: Attack)
signal chain_ended

@export var hitbox_scene: PackedScene
@export var projectile_scene: PackedScene

var attacking: bool = false
var player_damage: float

@onready var owner_entity: Entity = $".."
@onready var movement_component: MovementComponent = owner_entity.get_movement_component()
@onready var stats_component: StatsComponent = owner_entity.get_stats_component()

@onready var spawner: AttackSpawnerSystem = $AttackSpawnerSystem
@onready var executor: AttackExecutorSystem = $AttackExecutorSystem
@onready var combo: AttackComboSystem = $AttackComboSystem

func _ready() -> void:
	await get_tree().process_frame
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

func get_hitbox_scene() -> PackedScene:
	return hitbox_scene

func get_projectile_scene() -> PackedScene:
	return projectile_scene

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
