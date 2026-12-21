class_name Projectile extends Node2D

var attack_action: AttackAction
var context: AttackContextData
var spawner: AttackSpawnerSystem

var hitbox: HittingBox

var elapsed: float = 0.0

func _init(
		p_attack_action: AttackAction,
		p_context: AttackContextData,
		p_spawner: AttackSpawnerSystem
) -> void:
	attack_action = p_attack_action
	context = p_context
	spawner = p_spawner
	# make hitbox
	hitbox = HittingBox.new(
			attack_action,
			context
	)
	add_child(hitbox)
	hitbox.lifetime_ended.connect(queue_free)

func _exit_tree() -> void:
	for spawn_data in attack_action.spawned_attacks:
		if spawn_data.trigger == AttackSpawnData.SpawnTrigger.ON_EXPIRE:
			spawner.spawn_child_attack(
					spawn_data,
					get_current_attack_context()
			)

func get_current_attack_context() -> AttackContextData:
	var out_context: AttackContextData = AttackContextData.new(
			context.initiator,
			context.direction,
			global_position
	)
	out_context.chain = context.chain

	return out_context

func _process(delta: float) -> void:
	elapsed += delta

func _physics_process(delta: float) -> void:
	if context.direction == Vector2.ZERO:
		return
	if (elapsed < attack_action.movement.duration):
		global_position += context.direction * attack_action.movement.speed * delta
