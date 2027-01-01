class_name Plot
extends Interactable

enum State { SAPLING, EMPTY, PLANTED, GROWING, RIPE }

@export var stage_textures: Array[Texture2D] = [] ## art things, 0 is a dry seed, 1 is a sprout, 2 is a bush and 3 is ripe.
@export var sapling_textures: Array[Texture2D] = [] # 0 is 1-hit, 1 is two hit, 2 is three hit.

const GROW_TIME := 20.0
const YIELD := 3

var state: State = State.EMPTY
var growth: float = 0.0
var hits_left: int = 0

@onready var soil: PlaceholderSprite2D = $Soil
@onready var crop: PlaceholderSprite2D = $Crop

func _ready() -> void:
	_refresh()

func _process(delta: float) -> void:
	if state != State.GROWING:
		return
	var old_stage := _stage()
	growth += delta
	if growth >= GROW_TIME:
		state = State.RIPE
	if _stage() != old_stage:
		_refresh()

func get_action(pawn: Pawn) -> Act.Type:
	match state:
		State.SAPLING:
			return Act.Type.CHOP
		State.EMPTY:
			return Act.Type.PLANT if Game.seeds > 0 else Act.Type.NONE
		State.PLANTED:
			return Act.Type.WATER if pawn.can_charges > 0 else Act.Type.NONE
		State.RIPE:
			return Act.Type.HARVEST if pawn.basket + YIELD <= pawn.basket_cap else Act.Type.NONE
	return Act.Type.NONE

func perform(pawn: Pawn, action: Act.Type) -> void:
	match action:
		Act.Type.PLANT:
			Game.seeds -= 1
			plant()
		Act.Type.WATER:
			pawn.can_charges -= 1
			water()
		Act.Type.HARVEST:
			pawn.basket += YIELD
			clear()
		Act.Type.CHOP:
			chop()
			

func plant() -> void:
	state = State.PLANTED
	growth = 0.0
	_refresh()

func water() -> void:
	state = State.GROWING
	_refresh()

func clear() -> void:
	state = State.EMPTY
	growth = 0.0
	hits_left = 0
	_refresh()

func set_sapling(hits: int) -> void:
	state = State.SAPLING
	hits_left = hits
	_refresh()

func chop() -> void:
	hits_left -= 1
	if hits_left <= 0:
		clear()
	else:
		_refresh()

func _stage() -> int:
	match state:
		State.PLANTED:
			return 0
		State.GROWING:
			return 1 if growth < GROW_TIME * 0.5 else 2
		State.RIPE:
			return 3
	return -1

func _refresh() -> void:
	var wet := state == State.GROWING or state == State.RIPE
	soil.self_modulate = Color(0.7, 0.7, 0.7) if wet else Color.WHITE
	crop.visible = state != State.EMPTY
	
	
	if state == State.SAPLING:
		var i := clampi(hits_left - 1, 0, 2)
		crop.texture = sapling_textures[i] if i < sapling_textures.size() else null
		crop.placeholder_color = Color("1f5c3a")
		crop.placeholder_size = Vector2(24 + i * 8, 36 + i * 12)
		return
	
	var stage := _stage()
	if stage < 0:
		return
	crop.texture = stage_textures[stage] if stage < stage_textures.size() else null
	var colors: Array[Color] = [Color("d8c690"), Color("8bd35a"), Color("3f9b46"), Color("3b5bdb")]
	var sizes: Array[int] = [10, 20, 34, 40]
	crop.placeholder_color = colors[stage]
	crop.placeholder_size = Vector2(sizes[stage], sizes[stage])
	
