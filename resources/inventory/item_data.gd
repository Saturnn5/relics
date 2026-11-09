class_name ItemData extends Resource

enum Rarity {
	COMMON,
	UNCOMMON,
	RARE,
	EPIC,
	LEGENDARY
}

const TAG_SCRAP := 1
const TAG_RELIC := 2
const TAG_EQUIPMENT := 4
const TAG_RUNE := 8

@export_flags(
	"Scrap:1",
	"Relic:2",
	"Equipment:4",
	"Rune:8"
)
var tags : int

@export var id : int
@export var display_name : String
@export var description : String

@export var rarity : Rarity

@export var relic_data : RelicData
@export var equipment_data : EquipmentData
@export var rune_data : RuneData

@export var icon : Texture2D

@export var max_stack : int = 1 
@export var base_cost : int = 0

func has_tag(
	tag : int
) -> bool:
	return (tags & tag) != 0