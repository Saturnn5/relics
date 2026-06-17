class_name AttackHitboxData extends Resource

enum FollowMode {
	NONE,
	INITIATOR
}

const RectHitboxShapeDataScript := preload("res://GeneralNodes/AttackObjects/AttackShapeResources/rect_hitbox_shape_data.gd")

@export var shape_data : HitboxShapeData = RectHitboxShapeDataScript.new(Vector2(1, 1))
@export var offset : Vector2 = Vector2.ZERO
@export var is_projectile : bool = false
@export var lifespan : float
@export var follow_mode : FollowMode = FollowMode.NONE

var attack : Attack