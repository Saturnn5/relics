class_name InteractionMenuOption extends Control

@export var tooltip_scene: PackedScene = preload("res://scripts/user_interface/interaction_menu_ui/interaction_menu_option/interaction_tooltip/interaction_tooltip.tscn")

var active_tooltip: InteractionTooltip = null

var interaction: Interaction
var is_selected: bool = false

var outline_material: ShaderMaterial
const OUTLINE_SHADER: Shader = preload("res://data/shaders/white_outline.gdshader")

@onready var icon_texture: TextureRect = $Panel/TextureRect

func _ready() -> void:
	outline_material = ShaderMaterial.new()
	outline_material.shader = OUTLINE_SHADER

func initialize(
		in_interaction: Interaction
) -> void:
	interaction = in_interaction
	update_visual(interaction.icon)

func update_visual(
		in_icon: Texture2D,
) -> void:
	set_icon(in_icon)

func set_icon(in_icon: Texture2D) -> void:
	icon_texture.texture = in_icon

func set_selected(in_selected: bool) -> void:
	is_selected = in_selected
	if is_selected:
		icon_texture.material = outline_material
		show_tooltip()
	else:
		icon_texture.material = null
		hide_tooltip()

func show_tooltip() -> void:
	# clears any previously active tooltip
	if active_tooltip: hide_tooltip()
	
	active_tooltip = tooltip_scene.instantiate()
	add_child(active_tooltip)
	
	active_tooltip.position.y = active_tooltip.position.y + size.y + 1
	
	active_tooltip.initialize(interaction.display_name)

func hide_tooltip() -> void:
	if active_tooltip == null: return
	
	active_tooltip.queue_free()
	active_tooltip = null
	
