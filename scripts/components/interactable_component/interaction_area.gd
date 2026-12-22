class_name InteractionArea extends Area2D

signal on_interactable_entered(InteractionArea)
signal on_interactable_exited(InteractionArea)

var collision_shape: CollisionShape2D
var circle_shape: CircleShape2D

var interact_radius: float

var interaction_areas: Array[InteractionArea]
var owner_interactable: InteractableComponent

func _init(
		p_owner: InteractableComponent,
		p_radius: float
) -> void:
	owner_interactable = p_owner
	interact_radius = p_radius
	interaction_areas = []
	# set up for collisions
	collision_layer = 3
	collision_mask = 3
	# make circle shape
	circle_shape = CircleShape2D.new()
	circle_shape.radius = interact_radius
	# make collision shape
	collision_shape = CollisionShape2D.new()
	collision_shape.shape = circle_shape
	
	add_child(collision_shape)

func _ready() -> void:
	set_radius(interact_radius)
	
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _on_area_entered(area: Area2D) -> void:
	if area is not InteractionArea: return
	# check area owner
	var area_owner: InteractableComponent = area.owner_interactable
	if area_owner == null: return
	# if area owner is already being tracked, end.
	# otherwise, add to tracking
	if interaction_areas.has(area): return
	interaction_areas.append(area)
	
	on_interactable_entered.emit(area)

func _on_area_exited(area: Area2D) -> void:
	if area is not InteractionArea: return
	# check area owner
	var area_owner: InteractableComponent = area.owner_interactable
	if area_owner == null: return
		
	interaction_areas.erase(area)
	on_interactable_exited.emit(area)

func get_interactables() -> Array[InteractableComponent]:
	return interaction_areas.map(
			func(interaction_area: InteractionArea) -> InteractableComponent:
					return interaction_area.owner_interactable
	)

func set_radius(in_radius: float) -> void:
	if interact_radius == in_radius: return
	
	interact_radius = in_radius
	circle_shape.radius = in_radius

func set_owner_interactable(p_owner: InteractableComponent) -> void:
	owner_interactable = p_owner

func _exit_tree() -> void:
	owner_interactable = null