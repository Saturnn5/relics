class_name StatModifier extends Resource

# tied to values in entity_stats.gd
enum StatType {
	max_health,
	health_regen,
	health_regen_start,
	health_regen_rate,
	armor,
	damage_reduction,
	immunity_time,
	hurtbox_size,
	melee_damage,
	melee_proc_modifier,
	melee_speed,
	melee_crit_chance,
	melee_crit_damage,
	max_mana,
	mana_regen,
	mana_regen_start,
	mana_regen_rate,
	magic_damage,
	magic_proc_modifier,
	magic_cooldown,
	magic_cast_speed,
	magic_crit_chance,
	magic_crit_damage,
	movement_speed,
	acceleration,
	friction,
	attack_friction,
	dash_speed,
	dash_distance,
	dash_duration,
	dash_cooldown,
	dodge_chance,
	sight_range,
	interaction_range,
	interaction_speed,
	interaction_count,
	luck,
	inventory_size,
	equipment_inventory_size,
	rune_inventory_size
}

enum ModifierType {
# value should be 20 for 20% buff (if stat is 100)
	FLAT,
# value should be 0.2 for 20% buff
	ADDITIVE,
# value should be 1.2 for 20% buff
	MULTIPLICATIVE
}

@export var type: StatType
@export var modifier: ModifierType
@export var value: float

func _init(
		in_type: StatType = StatType.max_health,
		in_mod_type: ModifierType = ModifierType.FLAT,
		in_value: float = 0.0
) -> void:
	type = in_type
	modifier = in_mod_type
	value = in_value