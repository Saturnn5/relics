class_name AttackHitboxData extends Resource

enum FollowMode {
	NONE,
	INITIATOR
}

enum SpawnAnchor {
	ORIGIN,
	INITIATOR
}

const RectHitboxShapeDataScript := preload("res://resources/attack/attack_shape_resources/rect_hitbox_shape_data.gd")

@export var shape_data : HitboxShapeData = RectHitboxShapeDataScript.new(Vector2(1, 1))
@export var offset : Vector2 = Vector2.ZERO
@export var is_projectile : bool = false
@export var lifespan : float
@export var follow_mode : FollowMode = FollowMode.NONE
@export var spawn_anchor : SpawnAnchor = SpawnAnchor.INITIATOR

var attack : Attack