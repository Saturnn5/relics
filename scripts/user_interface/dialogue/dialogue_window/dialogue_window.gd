class_name DialogueWindow extends UIWindow

@onready var dialogue_display: DialogueDisplay = $PanelContainer/MarginContainer/VBoxContainer/DialogueSlotDisplay

@onready var button1: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/RightHeader/MoveButton1
@onready var button2: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/RightHeader/MoveButton2
@onready var close_button: Button = $PanelContainer/MarginContainer/VBoxContainer/ButtonHeader/RightHeader/CloseButton
@onready var title: Label = $PanelContainer/MarginContainer/VBoxContainer/Title
@onready var npc_text: Label = $PanelContainer/MarginContainer/VBoxContainer/NPCText
@onready var info: Label = $PanelContainer/MarginContainer/VBoxContainer/Footer/InventoryInfo

var inventory_component: InventoryComponent
var economy_component: EconomyComponent
var current_dialogues: Array[DialogueOptionUI]

func initialize(
		in_panel_manager: PanelUIManager,
		in_col: PanelUIManager.Column,
		in_inv_comp: InventoryComponent,
		in_greeting: DialogueOption = null
) -> void:
	move_button_1 = button1
	move_button_2 = button2
	super(in_panel_manager, in_col, in_inv_comp)
	
	current_dialogues = []
	dialogue_display.option_selected.connect(update_dialogue_display)
	title.text = "Dialogue"
	update_dialogue_display(in_greeting)
		
	close_button.pressed.connect(in_panel_manager.close_window_by_ref.bind(self))

func update_dialogue_display(
		selected_dialogue: DialogueOption = null
) -> void:
	npc_text.text = selected_dialogue.text
	dialogue_display.update_display(selected_dialogue)

func on_window_opened() -> void:
	pass

func on_window_closed() -> void:
	pass
