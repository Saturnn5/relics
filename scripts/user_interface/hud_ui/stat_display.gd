class_name StatDisplay extends Label

func update_value(StatType : String, value : float) -> void:
	text = StatType + ": " + str(value)