class_name Overlay
extends CanvasLayer

const INPUT_DELAY := 0.8

@onready var title_label: Label = $%Title
@onready var body_label: Label = $%Body
@onready var button: Button = $%Button

func _ready() -> void:
	visible = false

func show_card(title: String, body: String, button_text: String) -> void:
	title_label.text = title
	body_label.text = body
	button.text = button_text
	visible = true
	button.disabled = true
	await get_tree().create_timer(INPUT_DELAY).timeout
	button.disabled = false
	button.grab_focus()
	await button.pressed
	visible = false
	
	
