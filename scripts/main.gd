extends Node2D

@onready var farm: Farm = $World/Ground/Farm
@onready var pawns: Node2D = $World/Pawns
@onready var player: Player = $World/Pawns/Player
@onready var hud: HUD = $HUD

func _ready() -> void:
	player.farm = farm
	hud.player = player
	farm.sprout_saplings(3)
	player.action_done.connect(Game.record)
	Game.year_ended.connect(_on_year_ended)
	Game.start_year()

func _on_year_ended() -> void:
	print("Year %d done. Favorite job: %s" % [Game.year, Act.LABEL[Game.favorite_job()]])
