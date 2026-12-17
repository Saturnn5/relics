class_name InteractionComponent extends Node

@export var interact_area: Area2D

var target: Interactable = null
var interacting: bool = false
var menu_target: InteractableComponent = null

var interaction_range: float
var interaction_speed: float

@onready var collision_shape: CollisionShape2D = interact_area.get_node("CollisionShape2D")

@onready var action_buffer: ActionBufferComponent = $"../ActionBufferComponent" if $"..".has_node(
		"ActionBufferComponent") else null
@onready var stats_component: StatsComponent = $"..".get_stats_component()

func _ready() -> void:
	await get_tree().process_frame
	stats_component.on_stats_changed.connect(_on_stats_refreshed)
	_on_stats_refreshed()

func _process(_delta: float) -> void:
	# ensure target remains in range
	if target:
		if target.global_position.distance_squared_to(owner.global_position) \
				> interaction_range * interaction_range:
			if target is InteractableComponent: end_menu_interaction(target)
			target = null

func check_interact() -> void:
	if interacting or menu_target: return
	interacting = true

	var overlaps: Array[Area2D] = interact_area.get_overlapping_areas()
	target = null

	for area in overlaps:
		if area is Interactable:
			if target == null:
				target = area
			elif area.global_position.distance_squared_to(owner.global_position) \
					< target.global_position.distance_squared_to(owner.global_position):
				target = area

	if target:
		# /5 for debugging
		await get_tree().create_timer(interaction_speed / 5).timeout
		# after waiting, check if the interactable is still in range
		if interact_area.get_overlapping_areas().has(target):
			target.interact(owner)

	interacting = false

func _on_stats_refreshed() -> void:
	interaction_range = stats_component.get_interaction_range()
	interaction_speed = stats_component.get_interaction_speed()

	collision_shape.shape.radius = interaction_range

func begin_menu_interaction(in_target: InteractableComponent) -> bool:
	if menu_target != null:
		return false

	menu_target = in_target
	return true


func end_menu_interaction(in_target: InteractableComponent) -> void:
	if menu_target != in_target:
		return

	menu_target = null
