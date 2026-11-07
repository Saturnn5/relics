class_name StatBar extends ProgressBar

@onready var stat_label : Label = $StatLabel

func update_value(current_value: float, max_in: float) -> void:
	max_value = max_in
	value = current_value

	stat_label.text = str(current_value) + " / " + str(max_in)
