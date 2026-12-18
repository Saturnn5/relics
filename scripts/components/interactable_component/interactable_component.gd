class_name InteractableComponent extends Interactable

@export	var interactions: Array[Interaction] = []

var interact_radius: float = 12.0

var active_menu: InteractionMenu
var interacting_entity: Entity

@onready var collision_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	set_radius(interact_radius)

func _process(_delta: float) -> void:
	if active_menu != null:
		update_menu_position()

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

func open_interaction_menu(
		entity: Entity,
		available_interactions: Array[Interaction]
) -> void:
	var player_interaction: InteractionComponent = entity.get_interaction_component()
	if not player_interaction.begin_interaction(self):	return
	
	interacting_entity = entity

	active_menu = await UiManager.open_interaction_menu(available_interactions, global_position)

	active_menu.interaction_selected.connect(_on_interaction_selected)
	active_menu.menu_closed.connect(_on_menu_closed)
	
func update_menu_position() -> void:
	if active_menu == null:
		return

	var screen_position: Vector2 = get_viewport().get_canvas_transform() * global_position

	active_menu.global_position = screen_position - active_menu.size / 2.0

func close_interaction_menu() -> void:
	if active_menu == null: return
	
	UiManager.close_interaction_menu()
	active_menu = null
	
	interacting_entity.get_interaction_component().end_interaction(self)
	interacting_entity = null
	
func _on_interaction_selected(interaction: Interaction) -> void:
	interaction.execute(interacting_entity, get_parent() as Entity)
	close_interaction_menu()

func _on_menu_closed() -> void:
	close_interaction_menu()

func interact(entity: Entity) -> void:
	var available_interactions: Array[Interaction] = get_available_interactions(entity)
		
	if available_interactions.is_empty(): return
	
	if available_interactions.size() == 1:
		available_interactions[0].execute(entity, get_parent() as Entity)
		return
	
	open_interaction_menu(entity, available_interactions)

func try_reserve(entity: Entity) -> bool:
	if interacting_entity != null or entity == null: return false

	interacting_entity = entity
	return true

func release(entity: Entity) -> void:
	if interacting_entity != entity: return

	close_interaction_menu()
	
	interacting_entity = null

	
