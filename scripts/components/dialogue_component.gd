class_name DialogueComponent extends Node

@export var dialogues: Array[DialogueOption] = []

var active_window: DialogueWindow = null
var interactor: Entity = null
var is_active: bool = true

@onready var owner_entity: Entity = $".."

func _process(_delta: float) -> void:
	if !is_active: return
	if active_window == null: return

	if not is_instance_valid(active_window):
		active_window = null
		interactor = null
		return

	if interactor == null: return

	var stats: StatsComponent = interactor.get_stats_component()
	var interaction_range: float = stats.get_interaction_range() if stats != null else 12.0

	var distance_sqrd: float = owner_entity.global_position.distance_squared_to(interactor.global_position)
	if distance_sqrd > interaction_range * interaction_range:
		close_window()
		return

func start_dialogue(entity: Entity) -> void:

	if !is_active: return

	if is_instance_valid(active_window):
		close_window()
		return

	interactor = entity

	print("just before")
	active_window = UiManager.open_dialogue_panel(self)
	print("just after")
	
	if active_window:
		active_window.on_closed.connect(_on_window_closed)

func _on_window_closed() -> void:
	active_window = null
	interactor = null

func close_window() -> void:
	if is_instance_valid(active_window):
		var window_to_close: DialogueWindow = active_window
		active_window = null
		interactor = null
		if window_to_close.on_closed.is_connected(_on_window_closed):
			window_to_close.on_closed.disconnect(_on_window_closed)
		UiManager.close_window(window_to_close)
	else:
		active_window = null
		interactor = null

func set_inactive() -> void:
	is_active = false
	close_window()

func set_active() -> void:
	is_active = true
