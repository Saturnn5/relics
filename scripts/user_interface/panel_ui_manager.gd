class_name PanelUIManager extends Control

enum Column {
	LEFT,
	MIDDLE,
	RIGHT
}

enum Panel_Positions {
	DEFAULT,
	LEFT,
	MIDDLE,
	RIGHT
}

@onready var left_col: Control = $ColumnContainer/Left
@onready var middle_col: Control = $ColumnContainer/Middle
@onready var right_col: Control = $ColumnContainer/Right

var columns: Array[Control] = []
var active_windows: Array[UIWindow] = [null, null, null]

func _ready() -> void:
	columns.append(left_col)
	columns.append(middle_col)
	columns.append(right_col)

func open_window(
		window_scene: PackedScene,
		in_slot: Panel_Positions,
		inv_comp: InventoryComponent
) -> UIWindow:
	var slot: Column

	slot = get_slot(in_slot)

	clear_column(slot)

	var window: UIWindow = window_scene.instantiate() as UIWindow

	if window == null:
		print("window scene must have a control root")
		return

	window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	columns[slot].add_child(window)
	active_windows[slot] = window

	window.initialize(self, inv_comp)
	window.on_window_opened()

	return window

func open_shop_window(
		window_scene: PackedScene,
		in_slot: Panel_Positions,
		shop_inventory: ShopInventory,
		buyer_economy: EconomyComponent
) -> ShopWindow:
	var slot: Column

	slot = get_slot(in_slot)

	clear_column(slot)

	var window: ShopWindow = window_scene.instantiate() as ShopWindow

	if window == null:
		print("window scene must have a control root")
		return

	window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	columns[slot].add_child(window)
	active_windows[slot] = window

	window.initialize(self, null, shop_inventory, buyer_economy)
	window.on_window_opened()

	return window

func get_slot(
		preferred_slot: Panel_Positions=Panel_Positions.DEFAULT
) -> Column:
	# for left preference, open in leftmost slot
	if preferred_slot == Panel_Positions.LEFT:
		for i in active_windows.size():
			if active_windows[i] == null:
				match i:
					0:
						return Column.LEFT
					1:
						return Column.MIDDLE
					2:
						return Column.RIGHT
	# for right preference, open in rightmost slot
	elif preferred_slot == Panel_Positions.RIGHT:
		for i in active_windows.size():
			# iterate backwards
			if active_windows[2 - i] == null:
				match i:
					0:
						return Column.RIGHT
					1:
						return Column.MIDDLE
					2:
						return Column.LEFT
	# for middle or default/no preference, check middle -> right -> left
	for i in active_windows.size():
		# 0 -> 1, 1 -> 2, 2 -> 0
		if active_windows[(i + 1) % 3] == null:
			match i:
				0:
					return Column.MIDDLE
				1:
					return Column.RIGHT
				2:
					return Column.LEFT
	# fallback; when all columns are full, return right
	return Column.RIGHT

func close_window_by_col(column: Column) -> void:
	if column < Column.LEFT || column > Column.RIGHT:
		return

	var window: UIWindow = active_windows[column]

	if is_instance_valid(active_windows[column]):
		window.on_window_closed()
		window.close()

	active_windows[column] = null

func close_window_by_ref(window: UIWindow):
	for i in active_windows.size():
		if active_windows[i] == window:
			if is_instance_valid(active_windows[i]):
				active_windows[i].on_window_closed()
				active_windows[i].close()

			active_windows[i] = null


func clear_column(column: Column) -> void:
	close_window_by_col(column)

func clear_all() -> void:
	for column in range(Column.LEFT, Column.RIGHT + 1):
		clear_column(column)

func get_column_window(column: Column) -> UIWindow:
	if column < Column.LEFT || column > Column.RIGHT:
		return

	if ! is_instance_valid(active_windows[column]):
		return

	return active_windows[column]
