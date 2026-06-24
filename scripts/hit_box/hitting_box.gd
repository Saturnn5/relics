class_name HittingBox extends Area2D

signal hit_target(
	victim : Entity,
	attack : Attack,
	context : AttackContextData
)

signal chain_ended(
	context : AttackContextData
)

var attack : Attack
var action : AttackAction
var context : AttackContextData

var collider : CollisionShape2D

@onready var lifetime_component : LifetimeComponent = $LifetimeComponent

func _ready() -> void:
	area_entered.connect(_area_entered)
	lifetime_component.on_expired.connect(_on_expired)
	pass

func initialize(
	p_action : AttackAction,
	p_context : AttackContextData
) -> void:
	action = p_action
	attack = action.hitbox.attack
	context = p_context
		
	lifetime_component.start_lifetime(action.hitbox.lifespan)
	
	_apply_transform(action.hitbox.offset, context.direction)
	_build_shape(action.hitbox.shape_data)
	
	context.chain.active_objects += 1

func _apply_transform(
	offset : Vector2,
	direction : Vector2
) -> void:
	if direction != Vector2.ZERO:
		rotation = direction.angle() 
	else:
		rotation = 0.0
	
	position += offset.rotated(rotation - PI / 2)
	
func _build_shape(shape_data : HitboxShapeData) -> void:
	collider = CollisionShape2D.new()

	collider.shape = shape_data.create_shape()
	collider.debug_color = Color(1,0,0,0.5)
	# by default, hitboxes check against the player. This disables that
	# and checks against enemies
	set_collision_mask_value(2, false)
	set_collision_mask_value(9, true)
	
	add_child(collider)

func _area_entered(a : Area2D) -> void:
	if a is HurtingBox:
		# Check to disable entities' attacks from damaging the initiator
		if a.owner != context.initiator:
			a.apply_attack(attack)
			
			hit_target.emit(
				a.owner,
				attack,
				context
			)

func _on_expired():
	context.chain.active_objects -= 1
	if context.chain.active_objects <= 0:
		if action.spawned_attacks.size() <= 0:
			chain_ended.emit(context)
