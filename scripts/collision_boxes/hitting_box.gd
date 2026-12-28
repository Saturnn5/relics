class_name HittingBox extends Area2D

signal hit_target(
		victim: Entity,
		attack: Attack,
		context: AttackContextData
)

signal lifetime_ended()

signal chain_ended(context: AttackContextData)

var attack: Attack
var action: AttackAction
var context: AttackContextData

var collider: CollisionShape2D

var lifetime: LifetimeComponent

func _init(
		p_action: AttackAction,
		p_context: AttackContextData
) -> void:
	action = p_action
	attack = action.hitbox.attack
	context = p_context

	_build_shape(action.hitbox.shape_data)

	context.chain.active_objects += 1

func _ready() -> void:
	area_entered.connect(_area_entered)

	lifetime = LifetimeComponent.new(self)
	lifetime.start_lifetime(action.hitbox.lifespan)

func _build_shape(shape_data: HitboxShapeData) -> void:
	collider = CollisionShape2D.new()

	collider.shape = shape_data.create_shape()
	collider.debug_color = Color(1, 0, 0, 0.5)
	# by default, hitboxes check against the player. This disables that
	# and checks against enemies
	set_collision_mask_value(2, false)
	set_collision_mask_value(9, true)

	monitoring = true
	monitorable = false

	add_child(collider)

func _area_entered(a: Area2D) -> void:
	if not a is HurtboxArea: return
	if a.owner == context.initiator: return
	
	var hurtbox_area: HurtboxArea = a as HurtboxArea
	var hurtbox: HurtboxComponent = hurtbox_area.hurtbox_component
	
	hurtbox.apply_attack(attack)
	hit_target.emit(
			hurtbox.owner_entity,
			attack,
			context
	)

func _exit_tree():
	lifetime = null
	lifetime_ended.emit()
	
	context.chain.active_objects -= 1
	if context.chain.active_objects <= 0:
		if action.spawned_attacks.size() <= 0:
			chain_ended.emit(context)
