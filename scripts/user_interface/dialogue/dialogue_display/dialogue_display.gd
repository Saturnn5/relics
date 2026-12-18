class_name DialogueDisplay extends Control

@export var dialogue_option_ui_scene: PackedScene

signal option_selected(out_dialogue: DialogueOption)

var dialogue_options: Array[DialogueOptionUI]

#@onready var container: VBoxContainer = $Panel/VBoxContainer

func add_dialogue(
		dialogue: DialogueOption
) -> void:
	var dialogue_option: DialogueOptionUI = dialogue_option_ui_scene.instantiate()
	dialogue_option.initialize(dialogue)
	dialogue_option.option_selected.connect(option_selected.emit)
	
	print($Panel)
	print($Panel/VBoxContainer)
	#container.add_child(dialogue_option)

func populate_display(
		selected_dialogue: DialogueOption
) -> void:
	for option in selected_dialogue.next_dialogues:
		add_dialogue(option)

func clear_display() -> void:
	#for option in container.get_children():
	#	option.queue_free()
	pass

func update_display(
		selected_dialogue: DialogueOption
) -> void:
	clear_display()
	if not selected_dialogue or selected_dialogue.next_dialogues.size() == 0: return
	populate_display(selected_dialogue)