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

	var additive_totals: Dictionary[StatModifier.StatType, float] = {}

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
			
			StatModifier.ModifierType.MULTIPLICATIVE:
				pass
	# Apply the combined additive percentage for each stat.
	for stat in additive_totals.keys():
		current_stats.apply_modifier(
				StatModifier.new(
						stat,
						StatModifier.ModifierType.ADDITIVE,
						current_stats[stat] * (1.0 + additive_totals[stat])
				)
		)
	# Apply multiplicative modifiers.
	for buff in active_buffs:
		if buff.modifier.modifier == StatModifier.ModifierType.MULTIPLICATIVE:
			current_stats.apply_modifier(buff.modifier)

	on_stats_changed.emit()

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

func get_stat(stat: StatModifier.StatType) -> float: return current_stats.stats[stat]