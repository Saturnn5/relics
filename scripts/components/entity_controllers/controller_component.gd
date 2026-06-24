class_name ControllerComponent
extends Node

@onready var entity : Entity = $".."
@onready var action_buffer : ActionBufferComponent = $"../ActionBufferComponent"

func _ready() -> void:
	setup()

func setup() -> void:
	pass