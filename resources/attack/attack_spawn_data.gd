class_name AttackSpawnData extends Resource

enum DirectionType {
	INHERIT,
	ROTATED,
	ABSOLUTE
}

enum SpawnTrigger {
	IMMEDIATE,
	ON_EXPIRE,
	ON_HIT
}

@export var attack_move : AttackMove
@export var offset : Vector2 = Vector2.ZERO

@export var direction_type : DirectionType = DirectionType.INHERIT
@export var angle_offset_degrees : float = 0.0
@export var absolute_direction : Vector2 = Vector2.DOWN

@export var delay : float = 0.0
@export var trigger : SpawnTrigger = SpawnTrigger.IMMEDIATE
