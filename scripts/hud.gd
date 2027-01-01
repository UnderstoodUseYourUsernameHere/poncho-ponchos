class_name HUD
extends CanvasLayer

var player: Player

@onready var seeds_label: Label = $%Seeds
@onready var berries_label: Label = $%Berries
@onready var basket_label: Label = $%Basket
@onready var can_label: Label = $%Can
@onready var hint_label: Label = $%Hint
@onready var year_label: Label = $%Year
@onready var time_label: Label = $%Time

func _process(delta: float) -> void:
	if player == null:
		return
	year_label.text = "Year %d" % Game.year
	time_label.text = "Midnight in %d" % ceili(Game.time_left)
	seeds_label.text = "Seeds %d" % Game.seeds
	berries_label.text = "Berries %d" % Game.berries
	basket_label.text = "Basket %d/%d" % [player.basket, player.basket_cap]
	can_label.text = "Can %d/%d" % [player.can_charges, player.can_cap]
	var action := player.peek_action(player.target_cell())
	hint_label.text = "" if action == Act.Type.NONE else "[E] " + Act.LABEL[action]
