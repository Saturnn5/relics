class_name AttackDashData extends Resource

enum DashPhase {
	NONE,
	FORESWING,
	ACTIVE,
	BACKSWING
}
@export var dash_phase : DashPhase = DashPhase.NONE

@export var dash_distance : float = 0.0
@export var dash_duration : float = 0.0

@export var dash_curve : Curve

@export var stop_on_hit : bool = false
@export var lock_movement : bool = false