class_name InteractableComponent extends Component

var interaction_area: InteractionArea
var available_interactions: Dictionary[Interaction, bool]

var active_menu: InteractionMenu

var active_interaction_component: InteractionComponent

func _init(
		p_interactions: Array[Interaction]
) -> void:
	for interaction in p_interactions:
		available_interactions[interaction] = true
	
	active_menu = null
# this needs to be called!
func set_interaction_area(area: InteractionArea) -> void:
	interaction_area = area

func has_interaction(interaction: Interaction) -> bool:
	return available_interactions.has(interaction)

func get_available_interactions() -> Array[Interaction]:
	var common_interactions: Array[Interaction] = []
	
	for interaction in available_interactions.keys():
		if active_interaction_component.available_interactions.has(interaction):
			common_interactions.append(interaction)
	
	return common_interactions

func open_interaction_menu(common_interactions: Array[Interaction]) -> void:
	if not active_interaction_component.reserve_interactable(self):	return
	
	active_menu = await UiManager.open_interaction_menu(common_interactions, interaction_area.global_position)

	active_menu.interaction_selected.connect(_on_interaction_selected)
	active_menu.menu_closed.connect(_on_menu_closed)

# TODO: move logic to ui manager	
#func update_menu_position() -> void:
#	if active_menu == null:
#		return
#
#	var screen_position: Vector2 = get_viewport().get_canvas_transform() * global_position
#
#	active_menu.global_position = screen_position - active_menu.size / 2.0

func close_interaction_menu() -> void:
	if active_menu == null: return
	
	UiManager.close_interaction_menu()
	active_menu = null
	
	active_interaction_component.end_interaction(self)
	active_interaction_component = null
	
func _on_interaction_selected(interaction: Interaction) -> void:
	interaction.execute(active_interaction_component, self)
	close_interaction_menu()

func _on_menu_closed() -> void:
	close_interaction_menu()

func interact() -> void:
	var common_interactions: Array[Interaction] = get_available_interactions()
		
	if common_interactions.is_empty():
		return
	
	if common_interactions.size() == 1:
		common_interactions[0].execute(active_interaction_component, self)
		return
	
	open_interaction_menu(common_interactions)

func try_reserve(interaction_component: InteractionComponent) -> bool:
	if is_reserved() or interaction_component == null: return false

	active_interaction_component = interaction_component
	return true

func release(interaction_component: InteractionComponent) -> void:
	if active_interaction_component != interaction_component: return

	close_interaction_menu()
	
	active_interaction_component = null
	
func is_reserved() -> bool: return active_interaction_component != null

	
