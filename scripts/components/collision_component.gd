class_name CollisionComponent extends EntityComponent

const DEFAULT_SIZE: Vector2 = Vector2(8.0, 8.0)

var stats_component: StatsComponent

var hitbox: CollisionShape2D
var rectangle_shape: RectangleShape2D

var hitbox_scale: float = 1.0

func _init(p_owner: Entity) -> void:
	super(p_owner)

static func get_dependencies() -> Array[GDScript]:
	return [StatsComponent]

func setup(dependencies: Array[Component]) -> void:
	stats_component = dependencies[StatsComponent]

	_create_hitbox()

	stats_component.on_stats_changed.connect(_on_stats_refreshed)
	_on_stats_refreshed()

func _create_hitbox() -> void:
	owner_entity.set_collision_layer_value(1, true)
	owner_entity.set_collision_mask_value(5, true)

	rectangle_shape = RectangleShape2D.new()

	hitbox = CollisionShape2D.new()
	hitbox.shape = rectangle_shape

	owner_entity.add_child(hitbox)

func set_scale(scale: float) -> void:
	rectangle_shape.size = DEFAULT_SIZE
	hitbox.scale = Vector2.ONE * scale

func _refresh_hitbox() -> void:
	set_scale(hitbox_scale)
	hitbox.position = Vector2(
			0.0, 
			DEFAULT_SIZE.y * hitbox_scale / 2.0
	)

func _on_stats_refreshed() -> void:
	hitbox_scale = stats_component.get_hurtbox_size()
	_refresh_hitbox()