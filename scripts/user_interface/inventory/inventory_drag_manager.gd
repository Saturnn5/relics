extends Node

var item : ItemData
var quantity : int
var from_inventory : Inventory
var from_index : int

var icon : TextureRect
var active : bool = false

var ui_root : Control

func start_drag(
	p_item : ItemData,
	p_quantity : int,
	inv : Inventory,
	index : int,
	texture : Texture2D,
) -> void:
	item = p_item
	quantity = p_quantity
	from_inventory = inv
	from_index = index
	active = true
	
	icon = TextureRect.new()
	icon.texture = texture
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.size = Vector2(24, 24)
	
	ui_root.add_child(icon)

func update(pos : Vector2) -> void:
	if active and icon:
		icon.global_position = pos

func clear() -> void:
	active = false
	item = null
	quantity = 0
	from_inventory = null
	from_index = -1
	
	if icon:
		icon.queue_free()
		icon = null

func _process(delta: float) -> void:
	if active and icon:
		icon.global_position = get_viewport().get_mouse_position()