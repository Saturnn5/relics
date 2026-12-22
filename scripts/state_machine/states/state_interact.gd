class_name StateInteract extends State

var queued_interaction: bool = false

@onready var interaction_component: InteractionComponent = $"../../InteractionComponent"

func _ready() -> void:
	state_type = StateType.Type.INTERACT

func enter() -> void:
	queued_interaction = false

	interaction_component.start_interaction()

func process(_delta: float) -> int:
	if action_buffer.consume(Action.Type.INTERACT):
		queued_interaction = true

	if interaction_component.interacting:
		return StateType.Type.NULL

	if queued_interaction:
		queued_interaction = false

		interaction_component.start_interaction()

		return StateType.Type.NULL

	return StateType.Type.IDLE
