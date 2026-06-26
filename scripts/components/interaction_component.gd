class_name InteractionComponent extends Node

@export var interact_area : Area2D

@onready var action_buffer : ActionBufferComponent = $"../ActionBufferComponent" if $"..".has_node("ActionBufferComponent") else null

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
