class_name HurtboxComponent extends EntityComponent

var health_component: HealthComponent
var stats_component: StatsComponent

var area: HurtboxArea
var collision_shape: CollisionShape2D

const DEFAULT_SIZE: Vector2 = Vector2(8.0, 8.0)

var hurtbox_scale: float

signal hit_received(attack: Attack)

func _init(
		p_owner: Entity,
) -> void:
	super(p_owner)
	health_component = owner_entity.get_health_component()
	stats_component = owner_entity.get_stats_component()

	_make_collision_nodes()

	stats_component.on_stats_changed.connect(_on_stats_refreshed)
	_on_stats_refreshed()
	
func _make_collision_nodes() -> void:
	area = HurtboxArea.new()
	area.initialize(self)
	
	area.set_collision_layer_value(9, true)
	area.collision_mask = 0
	area.monitoring = false
	area.monitorable = true
	
	area.set_meta("hurtbox_component", self)
	
	collision_shape = CollisionShape2D.new()
	collision_shape.shape = RectangleShape2D.new()
	
	area.add_child(collision_shape)
	owner_entity.add_child(area)

func set_size(size: Vector2) -> void:
	var rect_shape: RectangleShape2D = collision_shape.shape as RectangleShape2D
	rect_shape.size = size

func apply_attack(attack: Attack) -> void:
	hit_received.emit(attack)
	health_component.attacked(attack)

func _on_stats_refreshed() -> void:
	hurtbox_scale = stats_component.get_hurtbox_size()
	# resize and reposition hurtbox
	set_size(DEFAULT_SIZE * hurtbox_scale)
	collision_shape.position = Vector2(
			0.0,
			DEFAULT_SIZE.y * hurtbox_scale / 2.0
	)