class_name EntityStats extends Resource

# tied to values in stat_modifier.gd
# max health of the entity
@export var max_health: float = 1.0
# how much health is recovered per healing tick
@export var health_regen: float = 1.0
# how long it takes after an attack or instance of damage to begin to recover health, in seconds
@export var health_regen_start: float = 1.0
# damage taken = (incoming damage - armor) * (1 - dmg reduction)
@export var armor: float = 1.0
@export var damage_reduction: float = 1.0
# time in seconds that the entity will be immune to damage after taking damage
@export var immunity_time: float = 0.5
# multiplier for size of the entity's hurtbox (1.0 = normal size = 8px by 8px)
@export var hurtbox_size: float = 1.0

@export var melee_damage: float = 1.0
# chance of on-hit effects to be applied (1.0 = no proc chance)
@export var proc_modifier: float = 1.0
@export var attack_speed: float = 1.0
@export var crit_chance: float = 1.0
# crit damage multiplier (1.0 = no crit damage)
@export var crit_damage: float = 1.0

@export var max_mana: float = 1.0
# how much mana is recovered per regeneration tick
@export var mana_regen: float = 1.0
# how long it takes after an attack or instance of damage to begin to recover mana, in seconds
@export var mana_regen_downtime: float = 1.0

@export var magic_damage: float = 1.0
# chance of on-hit effects to be applied (1.0 = no proc chance)
@export var magic_proc_modifier: float = 1.0
# cooldown between magic abilities, in seconds
@export var magic_cooldown: float = 1.0
# how fast the magic abilities are cast (1.0 = no speedup)
@export var magic_cast_speed: float = 1.0

@export var movement_speed: float = 1.0
@export var dash_speed: float = 1.0
@export var dash_distance: float = 1.0
@export var dash_cooldown: float = 1.0
# chance to evade damage from attacks (0 - 100%)
@export var dodge_chance: float = 1.0

# how far enemies will target you from and how far you will get targets from
@export var sight_range: float = 1.0
@export var interaction_range: float = 1.0
@export var interaction_speed: float = 1.0
# luck is used for every chance check
@export var luck: float = 1.0
@export var inventory_size: float = 1.0
@export var equipment_inventory_size: float = 1.0
@export var rune_inventory_size: float = 1.0

func apply_modifier(buff: StatModifier) -> void:
	var stat_name: String = StatModifier.StatType.keys()[buff.type]
	var current_value: float = get(stat_name)

	match buff.modifier:
		StatModifier.ModifierType.FLAT:
			current_value += buff.value
		StatModifier.ModifierType.ADDITIVE:
			current_value *= 1.0 + buff.value
		StatModifier.ModifierType.MULTIPLICATIVE:
			current_value *= buff.value

	set(stat_name, current_value)
