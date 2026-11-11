class_name ItemTooltip extends PanelContainer	

@onready var title_label: Label = $MarginContainer/VBoxContainer/Title
@onready var tag_label: Label = $MarginContainer/VBoxContainer/Tags
@onready var desc_label: Label = $MarginContainer/VBoxContainer/Description
@onready var cost_label: Label = $MarginContainer/VBoxContainer/Cost

var item_data : ItemData
var is_shop : bool
var cost_override: int

func setup(
		item: ItemData,
		is_shop_inventory: bool,
		custom_cost: int = -1
) -> void:
	item_data = item
	is_shop = is_shop_inventory
	cost_override = custom_cost

func _ready() -> void:
	update_display()

func update_display() -> void:
	if item_data == null:
		return

	# title
	title_label.text = item_data.display_name if item_data.display_name != "" else "Unknown item_data"
	title_label.add_theme_color_override("font_color", _get_rarity_color(item_data.rarity))
	# tags for scrap, equipment, relic, rune
	var tags_str: String = _get_tags_string(item_data)
	if tags_str != "":
		tag_label.text = tags_str
		tag_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	tag_label.visible = tag_label.text != ""
	# description
	if item_data.description != "":
		desc_label.text = item_data.description
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
	desc_label.visible = desc_label.text != ""
	# price for shop / base cost
	cost_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2)) # Gold color
	# get cost(s)
	var costs: Array[String] = []
	if is_shop:
		var price: int = cost_override if cost_override != -1 else item_data.base_cost
		costs.append("Price: %d coins" % price)
	if item_data.base_cost > 0:
		costs.append("Value: %d coins" % item_data.base_cost)
	# assign to label
	cost_label.text = "\n".join(costs)
	cost_label.visible = cost_label.text != ""

func _get_rarity_color(rarity: ItemData.Rarity) -> Color:
	match rarity:
		ItemData.Rarity.COMMON:
			return Color(0.9, 0.9, 0.9)     # White
		ItemData.Rarity.UNCOMMON:
			return Color(0.2, 0.8, 0.2)     # Green
		ItemData.Rarity.RARE:
			return Color(0.2, 0.5, 1.0)     # Blue
		ItemData.Rarity.EPIC:
			return Color(0.7, 0.2, 0.9)     # Purple
		ItemData.Rarity.LEGENDARY:
			return Color(1.0, 0.6, 0.0)     # Orange
		_:
			return Color.WHITE

func _get_tags_string(item: ItemData) -> String:
	var tags: Array[String] = []
	if item.has_tag(ItemData.TAG_EQUIPMENT):
		tags.append("Equipment")
	if item.has_tag(ItemData.TAG_RELIC):
		tags.append("Relic")
	if item.has_tag(ItemData.TAG_RUNE):
		tags.append("Rune")
	if item.has_tag(ItemData.TAG_SCRAP):
		tags.append("Scrap")
	return " - ".join(tags)
