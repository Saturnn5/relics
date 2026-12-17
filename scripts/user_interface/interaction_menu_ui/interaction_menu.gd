class_name InteractionMenu extends Control

@export var option_scene: PackedScene = preload("res://scripts/user_interface/interaction_menu_ui/interaction_menu_option/interaction_menu_option.tscn")

@export var radius: float = 50.0
@export var arc_angle: float = 120.0
@export var DEAD_ZONE: float = 12.0

signal interaction_selected(interaction: Interaction)
signal menu_closed

var options: Array[InteractionMenuOption] = []
var interactions: Array[Interaction] = []

var selected_option: InteractionMenuOption = null

@onready var option_container: Control = $OptionContainer

func _process(_delta: float) -> void:
	update_selection(get_local_mouse_position())

func initialize(in_interactions: Array[Interaction]) -> void:
	interactions = in_interactions
	populate_menu()
	
	await get_tree().process_frame

	position_options()

func clear_menu() -> void:
	for option in option_container.get_children():
		option.queue_free()
	
	selected_option = null
	
	for option in options:
		option.queue_free()
	
	options.clear()

func position_options() -> void:
	var count: int = options.size()
	if count == 0:
		return

	var start_angle: float = -90.0 - arc_angle / 2.0

	var min_position: Vector2 = Vector2.ZERO
	var max_position: Vector2 = Vector2.ZERO

	for i in range(count):
		var angle: float = start_angle

		if count > 1:
			angle += arc_angle * i / (count - 1)

		var radians: float = deg_to_rad(angle)

		var spot: Vector2 = Vector2(cos(radians), sin(radians)) * radius

		options[i].position = spot - options[i].size / 2.0

		var option_rect: Rect2 = Rect2(options[i].position, options[i].size)

		if i == 0:
			min_position = option_rect.position
			max_position = option_rect.end
		else:
			min_position = min_position.min(option_rect.position)
			max_position = max_position.max(option_rect.end)

	size = max_position - min_position

	for option: InteractionMenuOption in options:
		option.position -= min_position
		option.position.y -= option.size.y

func populate_menu() -> void:
	clear_menu()
	
	for interaction: Interaction in interactions:
		var option: InteractionMenuOption = option_scene.instantiate() as InteractionMenuOption
		option_container.add_child(option)
		option.initialize(interaction)
		options.append(option)

func set_selected_option(in_option: InteractionMenuOption) -> void:
	if selected_option == in_option:
		return

	if selected_option != null:
		selected_option.set_selected(false)

	selected_option = in_option

	if selected_option != null:
		selected_option.set_selected(true)

func update_selection(mouse_position: Vector2) -> void:
	var direction: Vector2 = mouse_position - size / 2.0

	var closest_option: InteractionMenuOption = null
	var closest_distance: float = -1.0
	
	if direction.length() < DEAD_ZONE:
		set_selected_option(null)
		return
	
	for option: InteractionMenuOption in options:
		var option_direction: Vector2 = option.position + option.size / 2.0 - size / 2.0

		var similarity: float = direction.normalized().dot(option_direction.normalized())

		if similarity > closest_distance:
			closest_distance = similarity
			closest_option = option

	set_selected_option(closest_option)

func get_selected_interaction() -> Interaction:
	if selected_option == null: return null
	
	return selected_option.get_interaction()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") or event.is_action_pressed("lmb"):
		if selected_option != null:
			interaction_selected.emit(selected_option.interaction)

		get_viewport().set_input_as_handled()

	elif event.is_action_pressed("ui cancel"):
		menu_closed.emit()
		get_viewport().set_input_as_handled()
	
