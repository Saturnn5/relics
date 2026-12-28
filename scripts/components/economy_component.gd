class_name EconomyComponent extends Component

var coins: int
var coin_mult: float
var infinite_coins: bool

signal coins_changed(new_amount: int, change: int)

func _init(
		in_coins: int = 10,
		in_coin_mult: float = 1.0,
		in_infinite_coins: bool = false
) -> void:
	coins = in_coins
	coin_mult = in_coin_mult
	infinite_coins = in_infinite_coins

func add_coins(num_coins: int) -> void:
	if infinite_coins: return
	
	coins += int(num_coins * coin_mult)
	coins_changed.emit(coins, num_coins)

func remove_coins(num_coins: int):
	if infinite_coins: return
	
	var result: int = coins - num_coins
	if result < 0:
		var change: int = coins
		coins = 0
		coins_changed.emit(coins, change)
	else:
		coins = result
		coins_changed.emit(coins, -num_coins)

func can_afford(num_coins: int) -> bool:
	if infinite_coins: return true
	
	return coins >= num_coins

func transaction(
		num_coins: int,
		other_economy: EconomyComponent
) -> bool:
	if ! can_afford(num_coins):
		return false

	remove_coins(num_coins)
	other_economy.add_coins(num_coins)
	return true

func get_coins() -> int: return coins
