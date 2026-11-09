class_name UIWindow extends Control

func initialize(
		_panel_manager : PanelUIManager,
		_inv_comp : InventoryComponent
) -> void:
	pass

func close() -> void:
	queue_free()

func on_window_opened() -> void:
	pass

func on_window_closed() -> void:
	pass