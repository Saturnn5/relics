class_name SpriteComponent extends EntityComponent

const DEFAULT_PADDING: int = 1
const DEFAULT_FLASH_DURATION: float = 0.1
const DEFAULT_FLASH_COLOR: Color = Color.WHITE

var sprite: Sprite2D
var texture: Texture2D

var flash_tween: Tween

func _init(
		p_owner: Entity,
		p_texture: Texture2D
) -> void:
	super(p_owner)
	texture = p_texture

	_create_sprite()

func _create_sprite() -> void:
	sprite = Sprite2D.new()
	sprite.texture = _create_padded_texture(texture)

	owner_entity.add_child(sprite)

func _create_padded_texture(
		source: Texture2D,
		padding: int = DEFAULT_PADDING
) -> ImageTexture:
	var image: Image = source.get_image()

	var padded_image: Image = Image.create(
			image.get_width() + padding * 2,
			image.get_height() + padding * 2,
			false,
			image.get_format()
	)

	padded_image.fill(Color.TRANSPARENT)

	padded_image.blit_rect(
			image,
			Rect2i(Vector2i.ZERO, image.get_size()),
			Vector2i(padding, padding)
	)

	return ImageTexture.create_from_image(padded_image)

func set_size(scale: float) -> void:
	sprite.scale = Vector2.ONE * scale

func flash_color(
		color: Color,
		duration: float = DEFAULT_FLASH_DURATION
) -> void:
	if flash_tween and flash_tween.is_running():
		flash_tween.kill()

	sprite.modulate = color

	flash_tween = sprite.create_tween()
	flash_tween.tween_property(
			sprite,
			"modulate",
			DEFAULT_FLASH_COLOR,
			duration
	)