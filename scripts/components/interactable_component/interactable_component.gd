class_name InteractableComponent extends Interactable

@export	var interactions: Array[Interaction] = []

var interact_radius: float = 12.0

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	set_radius(interact_radius)

func set_radius(in_radius: float) -> void:
	interact_radius = in_radius
	
	var circle: CircleShape2D = collision_shape.shape as CircleShape2D
	if circle != null:
		circle.radius = in_radius

func get_available_interactions(entity: Entity) -> Array[Interaction]:
	var available_interactions: Array[Interaction] = []
	var target_entity: Entity = get_parent() as Entity
	
	for interaction in interactions:
		if interaction.can_interact(entity, target_entity):
			available_interactions.append(interaction)
	
	return available_interactions

func interact(entity: Entity) -> void:
	print("interact called")
	var available_interactions: Array[Interaction] = get_available_interactions(entity)
	if available_interactions.size() == 0: return
	
	# bring up interaction wheel
	# for now we just get the first
	var selected_interaction: Interaction = available_interactions[0]
	
	selected_interaction.execute(entity, get_parent() as Entity)

	
