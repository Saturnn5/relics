class_name EntityStats extends Resource

@export var stats: Dictionary[StatModifier.StatType, float] = {
	StatModifier.StatType.max_health: 1.0,
	StatModifier.StatType.health_regen: 1.0,
	StatModifier.StatType.health_regen_start: 1.0,
	StatModifier.StatType.health_regen_rate: 1.0,
	StatModifier.StatType.armor: 1.0,
	StatModifier.StatType.damage_reduction: 1.0,
	StatModifier.StatType.immunity_time: 1.0,
	StatModifier.StatType.hurtbox_size: 1.0,
	StatModifier.StatType.melee_damage: 1.0,
	StatModifier.StatType.melee_proc_modifier: 1.0,
	StatModifier.StatType.melee_speed: 1.0,
	StatModifier.StatType.melee_crit_chance: 1.0,
	StatModifier.StatType.melee_crit_damage: 1.0,
	StatModifier.StatType.max_mana: 1.0,
	StatModifier.StatType.mana_regen: 1.0,
	StatModifier.StatType.mana_regen_start: 1.0,
	StatModifier.StatType.mana_regen_rate: 1.0,
	StatModifier.StatType.magic_damage: 1.0,
	StatModifier.StatType.magic_proc_modifier: 1.0,
	StatModifier.StatType.magic_cast_speed: 1.0,
	StatModifier.StatType.magic_crit_chance: 1.0,
	StatModifier.StatType.magic_crit_damage: 1.0,
	StatModifier.StatType.movement_speed: 1.0,
	StatModifier.StatType.acceleration: 1.0,
	StatModifier.StatType.friction: 1.0,
	StatModifier.StatType.attack_friction: 1.0,
	StatModifier.StatType.dash_speed: 1.0,
	StatModifier.StatType.dash_distance: 1.0,
	StatModifier.StatType.dash_duration: 1.0,
	StatModifier.StatType.dash_cooldown: 1.0,
	StatModifier.StatType.dodge_chance: 1.0,
	StatModifier.StatType.sight_range: 1.0,
	StatModifier.StatType.interaction_range: 1.0,
	StatModifier.StatType.interaction_speed: 1.0,
	StatModifier.StatType.interaction_count: 1.0,
	StatModifier.StatType.luck: 1.0,
	StatModifier.StatType.inventory_size: 1.0,
	StatModifier.StatType.equipment_inventory_size: 1.0,
	StatModifier.StatType.rune_inventory_size: 1.0
}

func apply_modifier(buff: StatModifier) -> void:
	var current_value: float = stats[buff.type]

	match buff.modifier:
		StatModifier.ModifierType.FLAT:
			stats[buff.type] += buff.value
		StatModifier.ModifierType.ADDITIVE:
			stats[buff.type] *= 1.0 + buff.value
		StatModifier.ModifierType.MULTIPLICATIVE:
			stats[buff.type] *= buff.value

	stats[buff.type] = current_value
