extends Node2D

@onready var farm: Farm = $World/Ground/Farm
@onready var pawns: Node2D = $World/Pawns
@onready var player: Player = $World/Pawns/Player

func _ready() -> void:
	player.farm = farm
