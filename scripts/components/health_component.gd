class_name HealthComponent extends EntityComponent

signal take_damage(damage: float)
signal death()
signal health_changed()

var stats_component: StatsComponent
var attack_component: AttackComponent

var max_health: float
var health: float
var health_regen: float
var health_regen_start: float
var armor: float
var damage_reduction: float
var immunity_time: float
var dodge_chance: float

@export var health_regen_rate: float = 1.0

var health_regen_start_timer: float
var health_regen_timer: float
var immunity_timer: float

func _init(p_owner_entity: Entity) -> void:
	super(p_owner_entity)
	owner_entity.register_for_process(self)
	stats_component = owner_entity.get_stats_component()
	attack_component = owner_entity.get_attack_component()

	stats_component.on_stats_changed.connect(_on_stats_refreshed)
	if attack_component:
		attack_component.attack_ended.connect(_on_attack_ended)
	_on_stats_refreshed()
	
	health_regen_start_timer = 0.0
	health_regen_timer = 0.0
	immunity_timer = 0.0
	
	health = max_health

func attacked(attack: Attack) -> void:

	if immunity_timer > 0:
		return

	health -= attack.damage
	_on_health_changed()
	take_damage.emit(attack.damage)

	immunity_timer = immunity_time
	health_regen_start_timer = health_regen_start

	if health <= 0:
		death.emit()
		owner_entity.queue_free()
	pass

func process_component(delta: float) -> void:
	if health < max_health:
		# health regen begins after health_regen_start seconds
		# and heals for health_regen every health_regen_rate seconds
		if health_regen_start_timer > 0.0:
			health_regen_start_timer -= delta
		if health_regen_start_timer <= 0.0:
			if health_regen_timer > 0.0:
				health_regen_timer -= delta
			else:
				health_regen_timer = health_regen_rate
				# find health after heal, if it is more than max health, heal to max
				# otherwise, check if at
				var potential_health: float = health + health_regen
				if potential_health >= max_health:
					health = max_health
					_on_health_changed()
				else:
					health = potential_health
					_on_health_changed()

	# immunity timer
	if immunity_timer > 0:
		immunity_timer -= delta

func _on_stats_refreshed() -> void:
	max_health = stats_component.get_max_health()
	health_regen = stats_component.get_health_regen()
	health_regen_start = stats_component.get_health_regen_start()
	armor = stats_component.get_armor()
	damage_reduction = stats_component.get_damage_reduction()
	immunity_time = stats_component.get_immunity_time()
	dodge_chance = stats_component.get_dodge_chance()

func _on_attack_ended() -> void:
	health_regen_start_timer = health_regen_start

func _on_health_changed() -> void:
	health_changed.emit()	
