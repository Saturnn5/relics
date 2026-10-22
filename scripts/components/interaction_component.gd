class_name InteractionComponent extends Node

@export var interact_area : Area2D

var interaction_range : float
var interaction_speed : float

@onready var collision_shape: CollisionShape2D = interact_area.get_node("CollisionShape2D")

@onready var action_buffer : ActionBufferComponent = $"../ActionBufferComponent" if $"..".has_node("ActionBufferComponent") else null
@onready var stats_component: StatsComponent = $"..".get_node("StatsComponent")

func _ready() -> void:
	stats_component.stats_refreshed.connect(_on_stats_refreshed)
	await get_tree().process_frame
	_on_stats_refreshed()

func check_interact() -> void:
	var interactables: Array[Area2D] = interact_area.get_overlapping_areas()
	
	if interactables.is_empty():
		return
	
	var closest : Interactable = null
	
	for area in interactables:
		if area is Interactable:
			if closest == null:
				closest = area
			elif area.global_position.distance_squared_to(owner.global_position) \
			< closest.global_position.distance_squared_to(owner.global_position):
				closest = area
	
	if closest:
		closest.interact(owner)

func _process(_delta: float) -> void:
	if action_buffer.consume(Action.Type.INTERACT):
		check_interact()

func _on_stats_refreshed() -> void:
	interaction_range = stats_component.get_interaction_range()
	interaction_speed = stats_component.get_interaction_speed()
	
	collision_shape.shape.radius = interaction_range
