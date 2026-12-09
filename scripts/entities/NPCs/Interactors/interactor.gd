class_name Interactor extends Entity

func _ready() -> void:
	state_machine.initialize(StateType.Type.IDLE)

func initialize(
		size: int,
		items: Array[ItemData],
		quantities: Array[int],
		prices: Array[int] = [],
		shop_economy: EconomyComponent = null
) -> void:
	$ShopComponent.initialize(size, items, quantities, prices, shop_economy)