class_name Projectile extends AttackSource

@onready var hitbox : HittingBox = $HittingBox
@onready var movement : ProjectileMovementComponent = $ProjectileMovementComponent
@onready var lifetime : Node = hitbox.lifetime_component

var attack_action : AttackAction
var context : AttackContextData
var spawner : AttackSpawnerSystem

func initialize(
	p_attack_action : AttackAction,
	p_context : AttackContextData,
	p_spawner : AttackSpawnerSystem
) -> void:
	attack_action = p_attack_action
	context = p_context
	
	spawner = p_spawner
	
	hitbox.initialize(
		attack_action,
		context
	)
	
	lifetime.re_owner(self)
	lifetime.on_expired.connect(_on_expired)

	if attack_action.movement != null and attack_action.movement.movement_type != AttackMovementData.MovementType.NONE:
		movement.setup(context.direction, attack_action.movement)
	else:
		movement.set_process(false)

func _on_expired() -> void:
	for spawn_data in attack_action.spawned_attacks:
		if spawn_data.trigger == AttackSpawnData.SpawnTrigger.ON_EXPIRE:
			spawner.spawn_attack(
				spawn_data,
				get_current_attack_context()
			)

func get_current_attack_context() -> AttackContextData:
	var out_context : AttackContextData = AttackContextData.new(
		context.initiator,
		context.direction,
		global_position
	)
	out_context.chain = context.chain
	
	#print(out_context.chain)
	
	return out_context
