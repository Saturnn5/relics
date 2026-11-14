class_name RectHitboxShapeData extends HitboxShapeData

@export var size: Vector2 = Vector2(1, 1)

func _init(p_size: Vector2 = Vector2(1, 1)) -> void:
	size = p_size

func create_shape() -> Shape2D:
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = size
	return rect
