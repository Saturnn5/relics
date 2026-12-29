class_name HurtboxComponent extends EntityComponent

const DEFAULT_SIZE: Vector2 = Vector2(8.0, 8.0)

signal hit_received(attack: Attack)

var health_component: HealthComponent
var stats_component: StatsComponent

var area: HurtboxArea
var collision_shape: CollisionShape2D
var rectangle_shape: RectangleShape2D

var hurtbox_scale: float = 1.0

func _init(p_owner: Entity) -> void:
	super(p_owner)

	health_component = owner_entity.get_health_component()
	stats_component = owner_entity.get_stats_component()

	_create_hurtbox()

	stats_component.on_stats_changed.connect(_on_stats_refreshed)
	_on_stats_refreshed()

func _create_hurtbox() -> void:
	area = HurtboxArea.new()
	area.initialize(self)

	area.set_collision_layer_value(9, true)
	area.collision_mask = 0
	area.monitoring = false
	area.monitorable = true

	rectangle_shape = RectangleShape2D.new()

	collision_shape = CollisionShape2D.new()
	collision_shape.shape = rectangle_shape

	area.add_child(collision_shape)
	owner_entity.add_child(area)

func set_scale(scale: float) -> void:
	rectangle_shape.size = DEFAULT_SIZE
	collision_shape.scale = Vector2.ONE * scale

func _refresh_hurtbox() -> void:
	set_scale(hurtbox_scale)
	collision_shape.position = Vector2(
			0.0, 
			DEFAULT_SIZE.y * hurtbox_scale / 2.0)
	

func apply_attack(attack: Attack) -> void:
	hit_received.emit(attack)
	health_component.attacked(attack)

func _on_stats_refreshed() -> void:
	hurtbox_scale = stats_component.get_hurtbox_size()
	_refresh_hurtbox()
