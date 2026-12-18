class_name DialogueComponent extends Node

@export var dialogues: Array[DialogueOption] = []

var current_dialogue: DialogueOption = null

func start_dialogue(_entity: Entity) -> void:
	var index: int = 0
	
	current_dialogue = dialogues[index]
	