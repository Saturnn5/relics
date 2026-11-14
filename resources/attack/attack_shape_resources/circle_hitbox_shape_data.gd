class_name CircleHitboxShapeData extends HitboxShapeData

@export var radius: float = 1.0

func _init(p_rad: float = 1.0) -> void:
	radius = p_rad

func create_shape() -> Shape2D:
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = radius
	return circle