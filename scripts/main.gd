extends Node2D

@onready var farm: Farm = $World/Ground/Farm
@onready var pawns: Node2D = $World/Pawns
@onready var player: Player = $World/Pawns/Player
@onready var hud: HUD = $HUD
@onready var overlay: Overlay = $Overlay

const MIN_SEEDS := 8
const HELPER_SCENE := preload("res://scenes/helper.tscn")
const GATE_CELL := Vector2i(10, 10)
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
	spawn_helper(Act.Type.NONE, Vector2(300, 400), 1)
	spawn_helper(Act.Type.WATER, Vector2(300, 400), 1)
	spawn_helper(Act.Type.HARVEST, Vector2(600, 600), 1)
	spawn_helper(Act.Type.PLANT, Vector2(473, 234), 1)
	spawn_helper(Act.Type.CHOP, Vector2(237, 222), 1)
	_send_to_gate()
	get_tree().paused = true
	await overlay.show_card(
		"Poncho & Ponchos",
		"\"HEY PONCHO!!!! STOP DAYDREAMING! I HAVE NEW SEEDS FOR YOU!\"\n\nWASD to move, E or Space to work.\nWhatever you do most, next years helper will do!",
		"Start Year 1")
	_begin_year()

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
	_begin_year()

func _winter() -> void:
	Game.year += 1
	Game.seeds = maxi(Game.seeds, MIN_SEEDS)
	for pawn: Pawn in pawns.get_children():
		pawn.new_year()
	farm.winter_reset()
	farm.sprout_saplings(2 + Game.year)
	_send_to_gate()

func _begin_year() -> void:
	get_tree().paused = false
	Game.start_year()

func _send_to_gate() -> void:
	player.position = Grid.cell_to_world(GATE_CELL)
	player.facing = Vector2i.UP

func spawn_helper(job: Act.Type, at: Vector2, born: int) -> void:
	var helper: Helper = HELPER_SCENE.instantiate()
	helper.job = job
	helper.born_year = born
	helper.farm = farm
	helper.position = at
	pawns.add_child(helper)
