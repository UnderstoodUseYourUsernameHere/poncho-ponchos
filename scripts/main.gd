extends Node2D

@onready var farm: Farm = $World/Ground/Farm
@onready var pawns: Node2D = $World/Pawns
@onready var player: Player = $World/Pawns/Player
@onready var hud: HUD = $HUD

func _ready() -> void:
	player.farm = farm
	hud.player = player
	farm.sprout_saplings(3)
