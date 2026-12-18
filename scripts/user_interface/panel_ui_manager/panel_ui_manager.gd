class_name PanelUIManager extends Control

enum Column {
	NOT_FOUND = -1,
	LEFT,
	MIDDLE,
	RIGHT
}

enum PanelPosition {
	DEFAULT,
	LEFT,
	MIDDLE,
	RIGHT
}

var columns: Array[Control] = []
var active_windows: Array[UIWindow] = [null, null, null]

var middle_column_input_layer: InputLayerEntry

@onready var left_col: Control = $ColumnContainer/Left
@onready var middle_col: Control = $ColumnContainer/Middle
@onready var right_col: Control = $ColumnContainer/Right

func _ready() -> void:
	columns.append(left_col)
	columns.append(middle_col)
	columns.append(right_col)

func open_window(
		window_scene: PackedScene,
		in_slot: PanelPosition,
		inv_comp: InventoryComponent = null,
		configure: Callable = Callable()
) -> UIWindow:
	print("running open window")
	print("vars: ", window_scene, " - ", in_slot, " - ", inv_comp, " - ", configure)
	var slot: Column = get_slot(in_slot)
	# probably useless
	if slot == Column.NOT_FOUND:
		return null

	var window: UIWindow = window_scene.instantiate() as UIWindow
	print("window instantiated")
	if window == null:
		return null

	clear_column(slot)

	window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	columns[slot].add_child(window)
	active_windows[slot] = window
	print("trying initialize")
	window.initialize(self, slot, inv_comp)
	print("window initialized")
	if configure.is_valid():
		configure.call(window)

	window.on_window_opened()
	update_input_layer()

	return window

func open_shop_window(
		window_scene: PackedScene,
		in_slot: PanelPosition,
		shop_inventory: ShopInventory,
		buyer_economy: EconomyComponent,
		shop_economy: EconomyComponent
) -> ShopWindow:
	var configure: Callable = func(window: UIWindow) -> void:
		(window as ShopWindow).initialize_shop(
				shop_inventory,
				buyer_economy,
				shop_economy
		)

	return open_window(
			window_scene,
			in_slot,
			shop_inventory.inventory_component,
			configure
	) as ShopWindow

func open_dialogue_window(
		window_scene: PackedScene,
		in_slot: PanelPosition,
		dialogue_component: DialogueComponent
) -> DialogueWindow:
	print("opening dialogue window")
	var configure: Callable = func(window: UIWindow) -> void:
		(window as DialogueWindow).initialize_dialogue(dialogue_component)
	
	return open_window(
			window_scene,
			in_slot,
			null,
			configure
	) as DialogueWindow

func get_slot(
		preferred_slot: PanelPosition=PanelPosition.DEFAULT
) -> Column:
	# for left preference, open in leftmost slot
	if preferred_slot == PanelPosition.LEFT:
		for i in active_windows.size():
			if active_windows[i] == null:
				# skip middle col when interactive ui is present
				if i == 1 and UiManager.is_interactive_ui_present(): continue
				return i as Column
	# for right preference, open in rightmost slot
	elif preferred_slot == PanelPosition.RIGHT:
		for i in active_windows.size():
			# skip middle col when interactive ui is present
			if i == 1 and UiManager.is_interactive_ui_present(): continue			
			# iterate backwards
			if active_windows[2 - i] == null:
				return (2 - i) as Column
	# for middle or default/no preference, check middle -> right -> left
	elif preferred_slot == PanelPosition.MIDDLE || preferred_slot == PanelPosition.DEFAULT:
		for i in active_windows.size():
			# skip middle col when interactive ui is present
			if i == 1 and UiManager.is_interactive_ui_present(): continue
			# 0 -> 1, 1 -> 2, 2 -> 0
			if active_windows[(i + 1) % 3] == null:
				return ((i + 1) % 3) as Column
	# fallback; when all columns are full/invalid, replace right window
	return Column.RIGHT

func close_window_by_col(column: Column) -> void:
	if column < Column.LEFT || column > Column.RIGHT:
		return

	var window: UIWindow = active_windows[column]

	if is_instance_valid(active_windows[column]):
		window.on_window_closed()
		window.close()

	active_windows[column] = null
	
	update_input_layer()

func close_window_by_ref(window: UIWindow):
	for i in active_windows.size():
		if active_windows[i] == window:
			close_window_by_col(i as Column)
			return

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

func get_window_column(window : UIWindow) -> Column:
	for i in active_windows.size():
		if active_windows[i] == window:
			return i as Column
	return Column.NOT_FOUND

func swap_windows(col_a: Column, col_b: Column) -> void:
	if col_a == col_b: return
	if col_a < Column.LEFT || col_a > Column.RIGHT || col_b < Column.LEFT || col_b > Column.RIGHT: return
	
	var win_a: UIWindow = active_windows[col_a]
	var win_b: UIWindow = active_windows[col_b]
	
	active_windows[col_a] = win_b
	active_windows[col_b] = win_a
	
	if is_instance_valid(win_a):
		columns[col_a].remove_child(win_a)
		columns[col_b].add_child(win_a)
		win_a.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		win_a.on_column_changed(col_b)

	if is_instance_valid(win_b):
		columns[col_b].remove_child(win_b)
		columns[col_a].add_child(win_b)
		win_b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		win_b.on_column_changed(col_a)
	
	update_input_layer()

func add_input_layer() -> InputLayerEntry:
	var entry: InputLayerEntry = InputManager.push_layer(self)

	entry.allowed_groups = [
		InputManager.InputGroup.MOVEMENT,
		InputManager.InputGroup.UI
	]

	entry.consumed_groups = [
		InputManager.InputGroup.COMBAT,
		InputManager.InputGroup.INTERACTION
	]
	
	return entry

func update_input_layer() -> void:
	var middle_window: UIWindow = active_windows[Column.MIDDLE]
	
	if is_instance_valid(middle_window):
		if middle_column_input_layer != null: return
		
		middle_column_input_layer = add_input_layer()
	elif middle_column_input_layer != null:
		InputManager.remove_layer(middle_column_input_layer)
		middle_column_input_layer = null