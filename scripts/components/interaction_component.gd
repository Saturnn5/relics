class_name InteractionComponent extends Node

@export var interact_area: Area2D

var interacting: bool = false
var reserved_targets: Array[InteractableComponent] = []

var interaction_range: float
var interaction_speed: float

@onready var collision_shape: CollisionShape2D = interact_area.get_node("CollisionShape2D")

@onready var owner_entity: Entity = $".."
@onready var action_buffer: ActionBufferComponent = $"../ActionBufferComponent" if owner_entity.has_node(
		"ActionBufferComponent") else null
@onready var stats_component: StatsComponent = owner_entity.get_stats_component()

func _ready() -> void:
	await get_tree().process_frame
	stats_component.on_stats_changed.connect(_on_stats_refreshed)
	_on_stats_refreshed()

func _process(_delta: float) -> void:
	# ensure target(s) remains in range
	for target in reserved_targets:
		if target.global_position.distance_squared_to(owner.global_position) \
					> interaction_range * interaction_range:
			end_interaction(target)
			break

func find_closest_target() -> Interactable:
	var closest_target: Interactable = null
	var closest_distance: float = INF

	for area in interact_area.get_overlapping_areas():
		if area is not Interactable: continue
		
		var distance: float = area.global_position.distance_squared_to(
				owner_entity.global_position)
		
		if distance < closest_distance:
			closest_distance = distance
			closest_target = area
	
	return closest_target

func check_interact() -> void:
	if interacting: return
	interacting = true
	
	var target: Interactable = null

	target = find_closest_target()
	
	if target == null:
		interacting = false
		return
	
	if not target.try_reserve(owner_entity):
		interacting = false
		return
	
	reserved_targets.append(target)
	# /5 for debugging
	await get_tree().create_timer(interaction_speed / 5).timeout

	if is_instance_valid(target):
		# after waiting, check if the interactable is still in range
		if interact_area.get_overlapping_areas().has(target):
			target.interact(owner)
		else:
			end_interaction(target)

	interacting = false

func _on_stats_refreshed() -> void:
	interaction_range = stats_component.get_interaction_range()
	interaction_speed = stats_component.get_interaction_speed()

	collision_shape.shape.radius = interaction_range

func begin_interaction(in_target: Interactable) -> bool:
	# if in_target hasn't been reserved by check_interact, return false
	if not reserved_targets.has(in_target): return false
	
	reserved_targets.append(in_target)
	return true

func end_interaction(in_target: Interactable) -> void:
	if not reserved_targets.has(in_target): return

	in_target.release(owner_entity)
	reserved_targets.erase(in_target)
