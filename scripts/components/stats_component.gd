class_name StatsComponent extends EntityComponent

signal on_stats_changed

var base_stats: EntityStats
var current_stats: EntityStats

var active_buffs: Array[ActiveBuff] = []
var next_buff_id: int = 0

func _init(p_owner_entity: Entity) -> void:
	super(p_owner_entity)
	owner_entity.register_for_process(self)
	
	base_stats = owner_entity.get_stats_resource()
	refresh_stats()

func add_buff(
		modifier: StatModifier,
		duration: float=-1.0
) -> int:
	var buff_id: int = next_buff_id
	next_buff_id += 1

	var active_buff: ActiveBuff= ActiveBuff.new(
			buff_id,
			modifier,
			duration
	)

	active_buffs.append(active_buff)
	refresh_stats()

	return buff_id

func remove_buff(id: int) -> void:
	for i in range(active_buffs.size()):
		if active_buffs[i].id == id:
			active_buffs.remove_at(i)
			refresh_stats()
			return

func refresh_stats() -> void:
	current_stats = base_stats.duplicate()

	var additive_totals: Dictionary = {}

	# Apply flat modifiers and collect additive percentages.
	for buff in active_buffs:
		match buff.modifier.modifier:
			StatModifier.ModifierType.FLAT:
				current_stats.apply_modifier(buff.modifier)

			StatModifier.ModifierType.ADDITIVE:
				var stat: int = buff.modifier.type

				if not additive_totals.has(stat):
					additive_totals[stat] = 0.0

				additive_totals[stat] += buff.modifier.value

	on_stats_changed.emit()

	# Apply the combined additive percentage for each stat.
	for stat in additive_totals:
		var stat_name: String = StatModifier.StatType.keys()[stat]
		var current_value: float = current_stats.get(stat_name)

		current_stats.set(
				stat_name,
				current_value * (1.0 + additive_totals[stat])
		)

	# Apply multiplicative modifiers.
	for buff in active_buffs:
		if buff.modifier.modifier == StatModifier.ModifierType.MULTIPLICATIVE:
			current_stats.apply_modifier(buff.modifier)

func process_component(delta: float) -> void:
	var expired_ids: Array[int] = []

	for buff in active_buffs:
		if buff.is_permanent():
			continue

		buff.remaining_time -= delta

		if buff.remaining_time <= 0.0:
			expired_ids.append(buff.id)

	for buff_id in expired_ids:
		remove_buff(buff_id)


func get_max_health() -> float: return current_stats.max_health
func get_health_regen() -> float: return current_stats.health_regen
func get_health_regen_start() -> float: return current_stats.health_regen_start
func get_armor() -> float: return current_stats.armor
func get_damage_reduction() -> float: return current_stats.damage_reduction
func get_immunity_time() -> float: return current_stats.immunity_time
func get_hurtbox_size() -> float: return current_stats.hurtbox_size
func get_melee_damage() -> float: return current_stats.melee_damage
func get_proc_modifier() -> float: return current_stats.proc_modifier
func get_attack_speed() -> float: return current_stats.attack_speed
func get_crit_chance() -> float: return current_stats.crit_chance
func get_crit_damage() -> float: return current_stats.crit_damage
func get_max_mana() -> float: return current_stats.max_mana
func get_mana_regen() -> float: return current_stats.mana_regen
func get_mana_regen_downtime() -> float: return current_stats.mana_regen_downtime
func get_magic_damage() -> float: return current_stats.magic_damage
func get_magic_proc_modifier() -> float: return current_stats.magic_proc_modifier
func get_magic_cooldown() -> float: return current_stats.magic_cooldown
func get_magic_cast_speed() -> float: return current_stats.magic_cast_speed
func get_movement_speed() -> float: return current_stats.movement_speed
func get_dash_speed() -> float: return current_stats.dash_speed
func get_dash_distance() -> float: return current_stats.dash_distance
func get_dash_cooldown() -> float: return current_stats.dash_cooldown
func get_dodge_chance() -> float: return current_stats.dodge_chance
func get_sight_range() -> float: return current_stats.sight_range
func get_interaction_range() -> float: return current_stats.interaction_range
func get_interaction_speed() -> float: return current_stats.interaction_speed
func get_luck() -> float: return current_stats.luck
func get_inventory_size() -> float: return current_stats.inventory_size
func get_equipment_inventory_size() -> float: return current_stats.equipment_inventory_size
func get_rune_inventory_size() -> float: return current_stats.rune_inventory_size
