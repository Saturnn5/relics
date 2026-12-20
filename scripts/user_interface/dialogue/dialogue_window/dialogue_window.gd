class_name DialogueWindow extends UIWindow

@onready var dialogue_display: DialogueDisplay = $PanelContainer/MarginContainer/VBoxContainer/DialogueDisplay

@onready var button1: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/RightHeader/MoveButton1
@onready var button2: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/RightHeader/MoveButton2
@onready var close_button: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/RightHeader/CloseButton
@onready var title: Label = $PanelContainer/MarginContainer/VBoxContainer/Title
@onready var npc_text: Label = $PanelContainer/MarginContainer/VBoxContainer/NPCText
@onready var info: Label = $PanelContainer/MarginContainer/VBoxContainer/Footer/InventoryInfo

var current_dialogues: Array[DialogueOptionUI]

signal on_closed

func _ready() -> void:
	close_button.pressed.connect(close_window)

func initialize(
		in_panel_manager: PanelUIManager,
		in_col: PanelUIManager.Column,
		in_inv_comp: InventoryComponent
) -> void:
	move_button_1 = button1
	move_button_2 = button2
	super(in_panel_manager, in_col, in_inv_comp)		

func initialize_dialogue(_in_dialogue_component: DialogueComponent) -> void:
	current_dialogues = []
	dialogue_display.option_selected.connect(update_dialogue_display)
	title.text = "Dialogue"

	update_dialogue_display()

func update_dialogue_display(
		selected_dialogue: DialogueOption = null
) -> void:
	npc_text.text = selected_dialogue.dialogue_text
	dialogue_display.update_display(selected_dialogue)

func close_window() -> void:
	if panel_manager:
		panel_manager.close_window_by_ref(self)

func on_window_opened() -> void:
	pass

func on_window_closed() -> void:
	on_closed.emit()
