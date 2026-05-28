class_name AttackMovementData
extends Resource

enum MovementType {
	NONE,
	LINEAR
}

@export var movement_type : MovementType = MovementType.NONE

@export var speed : float = 0.0
@export var duration : float = 0.0

@export var direction_mode : String = "forward" # or enum later