class_name ItemData extends Resource

enum Rarity {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC,
	LEGENDARY
}

enum ItemType {
	SCRAP,
	RELIC,
	EQUIPMENT,
	RUNE
}

@export var id : String
@export var display_name : String
@export var description : String

@export var rarity : Rarity
@export var item_type : ItemType

@export var icon : Texture2D

# @export var relic_data : RelicData
# @export var equipment_data : EquipmentData
# @export var rune_data : RuneData

@export var max_stack : int = 1