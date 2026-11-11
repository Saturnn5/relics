class_name UIWindow extends Control

var panel_manager: PanelUIManager
var column: PanelUIManager.Column
var move_button_1: Button
var move_button_2: Button

func initialize(
		in_panel_manager: PanelUIManager,
		slot: PanelUIManager.Column,
		_inv_comp: InventoryComponent
) -> void:
	panel_manager = in_panel_manager
	column = slot
	if move_button_1 and move_button_2:
		move_button_1.pressed.connect(button_1_pressed)
		move_button_2.pressed.connect(button_2_pressed)
	_update_move_button_visuals()

func close() -> void:
	queue_free()

func on_window_opened() -> void:
	pass

func on_window_closed() -> void:
	pass

func on_column_changed(new_col: PanelUIManager.Column) -> void:
	column = new_col
	_update_move_button_visuals()

func button_1_pressed() -> void:
	if panel_manager == null: return
	
	var target_col: PanelUIManager.Column
	
	match column:
		# left col -> [>] [>>]
		PanelUIManager.Column.LEFT:
			target_col = PanelUIManager.Column.MIDDLE
		# middle col -> [<] [>]
		PanelUIManager.Column.MIDDLE:
			target_col = PanelUIManager.Column.LEFT
		# right col -> [<<] [<]
		PanelUIManager.Column.RIGHT:
			target_col = PanelUIManager.Column.LEFT
	
	panel_manager.swap_windows(column, target_col)

func button_2_pressed() -> void:
	if panel_manager == null: return

	var target_col: PanelUIManager.Column

	match column:
		# left col -> [>] [>>]
		PanelUIManager.Column.LEFT:
			target_col = PanelUIManager.Column.RIGHT
		# middle col -> [<] [>]
		PanelUIManager.Column.MIDDLE:
			target_col = PanelUIManager.Column.RIGHT
		# right col -> [<<] [<]
		PanelUIManager.Column.RIGHT:
			target_col = PanelUIManager.Column.MIDDLE

	panel_manager.swap_windows(column, target_col)

func _update_move_button_visuals() -> void:
	if move_button_1 == null or move_button_2 == null:
		return

	match column:
		PanelUIManager.Column.LEFT:
			move_button_1.text = ">"
			move_button_1.tooltip_text = "Swap to MIDDLE slot"
			move_button_2.text = ">>"
			move_button_2.tooltip_text = "Swap to RIGHT slot"
		PanelUIManager.Column.MIDDLE:
			move_button_1.text = "<"
			move_button_1.tooltip_text = "Swap to LEFT slot"
			move_button_2.text = ">"
			move_button_2.tooltip_text = "Swap to RIGHT slot"
		PanelUIManager.Column.RIGHT:
			move_button_1.text = "<<"
			move_button_1.tooltip_text = "Swap to LEFT slot"
			move_button_2.text = "<"
			move_button_2.tooltip_text = "Swap to MIDDLE slot"