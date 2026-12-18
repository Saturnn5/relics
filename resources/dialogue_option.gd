class_name DialogueOption extends Resource

# Text displayed after this option is selected
@export var text: String = ""
# Text displayed when this option is selectable
@export var option_text: String = ""

@export var coin_cost: int = 0
@export var item_cost: ItemData = null
@export var item_quantity: int = 0
# how much reputation is needed to select this option, neutral rep is 0-2
@export var reputation_needed: float = 0

@export var result_item: ItemData = null
@export var result_quantity: int = 0
@export var result_coins: int = 0
@export var open_shop: bool = false

@export var next_dialogues: Array[DialogueOption] = []