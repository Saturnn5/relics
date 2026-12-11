class_name InteractionMenuOption extends Control

@export var tooltip_scene: PackedScene = preload("res://scripts/user_interface/interaction_menu_ui/interaction_menu_option/interaction_tooltip/interaction_tooltip.tscn")

var interaction: Interaction
var is_selected: bool = false

@onready var icon_texture: TextureRect = $Panel/TextureRect

func initialize(
		in_interaction: Interaction
) -> void:
	interaction = in_interaction
	update_visual(interaction.icon, interaction.display_name)
	print(interaction.display_name)
	print(global_position)

func update_visual(
		in_icon: Texture2D,
		in_text: String
) -> void:
	set_icon(in_icon)
	set_text(in_text)

func set_icon(in_icon: Texture2D) -> void:
	icon_texture.texture = in_icon

func set_text(in_text: String) -> void:
	tooltip_text = in_text

func set_selected(in_selected: bool) -> void:
	is_selected = in_selected

func _make_custom_tooltip(_for_text: String) -> Object:
	# check if interaction is valid?
	# menu option doesn't store interaction

	var tooltip: InteractionTooltip = tooltip_scene.instantiate()
	tooltip.initialize(interaction.display_name)
	return tooltip 
