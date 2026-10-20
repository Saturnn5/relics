class_name StatModifier extends Resource

# tied to values in entity_stats.gd
enum stat_type {
	max_health,
	health_regen,
	health_regen_downtime,
	armor,
	damage_reduction,
	hurtbox_size,
	melee_damage,
	proc_modifier,
	attack_speed,
	crit_chance,
	crit_damage,
	max_mana,
	mana_regen,
	mana_regen_downtime,
	magic_damage,
	magic_proc_modifier,
	magic_cooldown,
	magic_cast_speed,
	movement_speed,
	dash_speed,
	dash_distance,
	dash_cooldown,
	dodge_chance,
	sight_range,
	interaction_range,
	interaction_speed,
	luck,
}

enum modifier_type {
	# value should be 20 for 20% buff (if stat is 100)
	FLAT,
	# value should be 0.2 for 20% buff
	ADDITIVE,
	# value should be 1.2 for 20% buff
	MULTIPLICATIVE
}

@export var type : stat_type
@export var modifier : modifier_type
@export var value : float

func _init(in_type : stat_type, in_mod_type : modifier_type, in_value : float) -> void:
	type = in_type
	modifier = in_mod_type
	value = in_value