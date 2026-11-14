class_name ShopComponent extends Node2D

@onready var shop: ShopInteractable = $ShopInteractable

func initialize(
		size: int,
		items: Array[ItemData],
		quantities: Array[int],
		prices: Array[int],
) -> void:
	shop.initialize(size, items, quantities, prices)
	activate_shop()

func deactivate_shop() -> void:
	shop.set_inactive()

func activate_shop() -> void:
	shop.set_active()
