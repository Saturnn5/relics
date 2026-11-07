class_name UIWindow extends Control

func initialize(
		_inv_comp : InventoryComponent,
		_panel_manager : PanelUIManager
) -> void:
	pass

func close() -> void:
	queue_free()

func on_window_opened() -> void:
	pass

func on_window_closed() -> void:
	pass