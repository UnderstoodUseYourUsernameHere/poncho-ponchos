extends Node2D

@onready var farm: Farm = $World/Ground/Farm
@onready var pawns: Node2D = $World/Pawns
@onready var player: Player = $World/Pawns/Player
@onready var hud: HUD = $HUD
@onready var overlay: Overlay = $Overlay

const MIN_SEEDS := 8
const JOB_TITLES := {
	Act.Type.NONE: "THE DREAMER",
	Act.Type.HARVEST: "THE HARVESTER",
	Act.Type.WATER: "THE WATERER",
	Act.Type.PLANT: "THE PLANTER",
	Act.Type.CHOP: "THE CHOPPER"
}

func _ready() -> void:
	player.farm = farm
	hud.player = player
	farm.sprout_saplings(3)
	player.action_done.connect(Game.record)
	Game.year_ended.connect(_on_year_ended)
	Game.start_year()

func _on_year_ended() -> void:
	get_tree().paused = true
	var job := Game.favorite_job()
	var s := Game.stats
	var body := "Harvested %d  Watered %d  Planted %d  Chopped %d\n\nYear %d Poncho becomes %s" % [
		s[Act.Type.HARVEST], s[Act.Type.WATER], s[Act.Type.PLANT], s[Act.Type.CHOP],
		Game.year, JOB_TITLES[job],
	]
	await overlay.show_card("Happy New Year!", body, "Start Year %d" % (Game.year + 1))
	_winter()
	get_tree().paused = false
	Game.start_year()

func _winter() -> void:
	Game.year += 1
	Game.seeds = maxi(Game.seeds, MIN_SEEDS)
	for pawn: Pawn in pawns.get_children():
		pawn.new_year()
	farm.winter_reset()
	farm.sprout_saplings(2 + Game.year)
