class_name DialogueOptionUI extends Control

signal option_selected(out_dialogue: DialogueOption)

var dialogue: DialogueOption
@onready var button: Button = $Button

func initialize(
	in_dialogue: DialogueOption
) -> void:
	dialogue = in_dialogue

func _on_ready():
	button.pressed.connect(on_pressed)

func set_dialogue_option(in_dialogue: DialogueOption):
	dialogue = in_dialogue
	button.set_text(dialogue.option_text)

func on_pressed():
	option_selected.emit(dialogue)