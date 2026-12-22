class_name InteractionComponent extends EntityComponent

@export var interaction_count: int = 1

var action_buffer: ActionBufferComponent
var stats_component: StatsComponent
var interaction_area: InteractionArea

var available_interactions: Dictionary[Interaction, bool]

var interacting: bool = false
# interactables that are currently being interacted with
var active_targets: Array[InteractableComponent]

var interaction_range: float
var interaction_speed: float

func _init(
		p_owner: Entity,
		p_interaction_area: InteractionArea
) -> void:
	super(p_owner)
	action_buffer = owner_entity.get_action_buffer()
	stats_component = owner_entity.get_stats_component()
	interaction_area = p_interaction_area
	
	active_targets = []
	
	interaction_area.on_interactable_exited.connect(release_interactable)

func _ready() -> void:
	# connect to stats and update stats
	stats_component.on_stats_changed.connect(_on_stats_refreshed)
	_on_stats_refreshed()
	
	interaction_area.set_radius(interaction_range)
		
func find_closest_targets(count: int = 1) -> Array[InteractableComponent]:
	var candidates: Array[InteractableComponent] = []
	# append non-reserved interactables to candidates
	for target: InteractableComponent in interaction_area.get_interactables():
		if target.is_reserved(): continue
		
		candidates.append(target)
	# sort candidates by distance to interaction area
	candidates.sort_custom(
		func(a: InteractableComponent, b: InteractableComponent) -> bool:
			return (
				a.global_position.distance_squared_to(interaction_area.global_position)
					< b.global_position.distance_squared_to(interaction_area.global_position)
			)	
	)
	# trim candidates to count & return
	candidates.resize(mini(count, candidates.size()))
	return candidates

func start_interaction() -> void:
	if interacting: return
	interacting = true
	
	var targets: Array[InteractableComponent] = find_closest_targets(interaction_count)
	var invalid_targets: Array[InteractableComponent] = []
	# reserve interactables and add to reserved. Add to invalid_targets if not reserved
	for target: InteractableComponent in targets:
		if not reserve_interactable(target):
			invalid_targets.append(target)
	# remove targets that couldn't be reserved
	for target: InteractableComponent in invalid_targets:
		targets.erase(target)
	# if no targets are reserved, end interaction
	if targets.is_empty():
		interacting = false
		return
	# make targets the active targets
	active_targets = targets
	# delegate completion to complete_interaction
	# debug: /5 
	owner_entity.get_tree().create_timer(interaction_speed / 5.0).timeout.connect(complete_interaction)

func complete_interaction() -> void:
	var targets: Array[InteractableComponent] = active_targets.duplicate()
	# for each target, interact and remove as an active target
	for target in targets:
		if is_instance_valid(target):
			target.interact()
		
		release_interactable(target)

	interacting = false

func _on_stats_refreshed() -> void:
	interaction_range = stats_component.get_interaction_range()
	interaction_speed = stats_component.get_interaction_speed()

	interaction_area.set_radius(interaction_range)

func reserve_interactable(in_target: InteractableComponent) -> bool:
	# if in_target has been reserved, return false
	if in_target.is_reserved(): return false
	
	if not in_target.try_reserve(self): return false
	
	return true

func release_interactable(in_target: InteractableComponent) -> void:
	# remove from active targets
	if active_targets.has(in_target):
		active_targets.erase(in_target)
	
	if not in_target.is_reserved(): return
	# if it is reserved, release it and remove
	if is_instance_valid(in_target):
		in_target.release(self)
