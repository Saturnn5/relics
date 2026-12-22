class_name ItemPickupInteractionArea extends InteractionArea

var item: ItemData

var sprite: Sprite2D
var label: Label

func _init(
		p_owner: InteractableComponent,
		p_radius: float,
		p_item: ItemData,
		p_count: int,
		p_position: Vector2
) -> void:
	super(p_owner, p_radius)
	global_position = p_position
	item = p_item
	# sprite
	sprite = Sprite2D.new()
	sprite.texture = item.icon
	add_child(sprite)
	# label
	var control: Control = Control.new()

	label = label.new()
	label.set_text(str(p_count))
	label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	label.set_size(Vector2(10.0, 10.0))
	label.set_position(Vector2(3, -14.0))
	control.add_child(label)

func set_count(in_count: int) -> void:
	label.text = str(in_count)

func set_texture(in_texture: Texture2D) -> void:
	sprite.texture = in_texture	