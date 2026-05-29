class_name DetectionComponent extends Node

var target : Entity = null

@export var detection_area : Area2D
@onready var attack : State = $"../StateMachine/Attack"
@onready var state_machine : EntityStateMachine = $"../StateMachine"

func _ready():
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body is Entity:
		target = body
		state_machine.change_state(attack)

func _on_body_exited(body):
	if body == target:
		target = null

func get_target() -> Entity:
	return target

func has_target() -> bool:
	return target != null