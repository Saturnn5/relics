class_name EconomyComponent extends Node

var coins : int = 10
var coin_mult : float = 1.0

signal coins_changed(new_amount : int, change : int)

func add_coins(num_coins : int) -> void:
	coins += int(num_coins * coin_mult)
	coins_changed.emit(coins, num_coins)

func remove_coins(num_coins : int):
	var result : int = coins - num_coins
	if result < 0:
		var change : int = coins
		coins = 0
		coins_changed.emit(coins, change)
	else:
		coins = result
		coins_changed.emit(coins, -num_coins)

func can_afford(num_coins : int) -> bool:
	return coins >= num_coins

func transaction(num_coins : int) -> bool:
	if !can_afford(num_coins):
		return false
	
	remove_coins(num_coins)
	return true

func get_coins() -> int: return coins