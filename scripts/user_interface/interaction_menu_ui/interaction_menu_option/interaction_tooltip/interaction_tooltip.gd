class_name InteractionTooltip extends PanelContainer

@onready var title: Label = $MarginContainer/VBoxContainer/Title

func initialize(
		in_text: String
) -> void:
	title.text = in_text
	await get_tree().process_frame
	reset_size()
