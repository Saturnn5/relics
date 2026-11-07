class_name PanelUIManager extends Control

enum Column {
	LEFT,
	MIDDLE,
	RIGHT
}

@onready var left_col : Control = $ColumnContainer/Left
@onready var middle_col : Control = $ColumnContainer/Middle
@onready var right_col : Control = $ColumnContainer/Right

var columns : Array[Control] = []
var active_windows : Array[UIWindow] = [null, null, null]

func _ready() -> void:
	columns.append(left_col)
	columns.append(middle_col)
	columns.append(right_col)

func initialize() -> void:
	pass

func open_window(
		window_scene : PackedScene,
		column : Column,
		inv_comp : InventoryComponent
) -> UIWindow:
	if column < Column.LEFT || column > Column.RIGHT:
		print("invalid ui column")
		return
	
	clear_column(column)
	
	var window : UIWindow = window_scene.instantiate() as UIWindow
	
	if window == null:
		print("window scene must have a control root")
		return
	
	window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	columns[column].add_child(window)
	active_windows[column] = window
	
	window.initialize(inv_comp)
	window.on_window_opened()
	
	return window

func close_window(column : Column) -> void:
	if column < Column.LEFT || column > Column.RIGHT:
		return
	
	var window : UIWindow = active_windows[column]
	
	if is_instance_valid(active_windows[column]):
		window.on_window_closed()
		window.close()
	
	active_windows[column] = null

func clear_column(column : Column) -> void:
	close_window(column)

func clear_all() -> void:
	for column in range(Column.LEFT, Column.RIGHT + 1):
		clear_column(column)

func get_column_window(column : Column) -> UIWindow:
	if column < Column.LEFT || column > Column.RIGHT:
		return
	
	if !is_instance_valid(active_windows[column]):
		return
	
	return active_windows[column]
