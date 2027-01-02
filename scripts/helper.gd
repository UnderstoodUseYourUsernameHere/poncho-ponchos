class_name Helper
extends Pawn

@onready var sprite: PlaceholderSprite2D = $Sprite
@onready var tag: Label = $Tag

const REACH := 48.0
const RETHINK_TIME := 0.6
const SPEED_FACTOR := 0.7
const WORK_TIME_FACTOR = 1.5
const LOOKS := {
	Act.Type.NONE: ["Dreamer", Color("c9a0dc")],
	Act.Type.HARVEST: ["Harvester", Color("e0575b")],
	Act.Type.WATER: ["Waterer", Color("4aa3df")],
	Act.Type.PLANT: ["Planter", Color("e8d44d")],
	Act.Type.CHOP: ["Chopper", Color("7d5a3c")]
}

var job: Act.Type = Act.Type.NONE
var born_year: int = 1

var _goal: Interactable
var _goal_action: Act.Type = Act.Type.NONE
var _rethink: float = 0.0
var _wander_to: Vector2
var _wander_wait: float = 0.5

func _ready() -> void:
	_wander_to = position
	var look: Array = LOOKS[job]
	sprite.placeholder_color = look[1]
	if sprite.texture != null:
		sprite.self_modulate = look[1].lightened(0.5)
	tag.text = "Y%d %s" % [born_year, look[0]]

func inherit(source: Pawn) -> void:
	move_speed = source.move_speed * SPEED_FACTOR
	work_time_mult = source.work_time_mult * WORK_TIME_FACTOR
	can_cap = source.can_cap
	can_charges = source.can_cap
	basket_cap = source.basket_cap

func _physics_process(delta: float) -> void:
	if farm != null and not is_busy():
		_drive(delta)
	super(delta)

func new_year() -> void:
	super()
	_goal = null
	_wander_to = position

func _drive(delta: float) -> void:
	if job == Act.Type.NONE:
		_wander(delta)
		return
	
	_rethink -= delta
	var stale := _goal != null and _goal.get_action(self) != _goal_action
	if _rethink <= 0.0 or stale:
		_choose_goal()
	
	if _goal == null:
		set_move_input(Vector2.ZERO)
		return
	
	var to_goal := _goal.position - position
	if to_goal.length() > REACH:
		set_move_input(to_goal)
	else:
		set_move_input(Vector2.ZERO)
		facing = to_facing(to_goal)
		try_act(_goal.cell)

func _choose_goal() -> void:
	_rethink = RETHINK_TIME
	farm.release(self)
	_goal = _find_goal()
	if _goal == null:
		return
	_goal_action = _goal.get_action(self)
	if _goal_action == Act.Type.NONE:
		_goal = null
	elif _goal is Plot:
		farm.claim(_goal.cell, self)

func _find_goal() -> Interactable:
	match job:
		Act.Type.WATER:
			var well: Station = farm.stations[Station.Kind.WELL]
			if can_charges == 0:
				return well
			var dry := farm.nearest_plot(Plot.State.PLANTED, self)
			if dry:
				return dry
			return well if can_charges < can_cap else null
		Act.Type.HARVEST:
			if basket + Plot.YIELD <= basket_cap:
				var ripe := farm.nearest_plot(Plot.State.RIPE, self)
				if ripe:
					return ripe
			return farm.stations[Station.Kind.CRATE] if basket > 0 else null
		Act.Type.PLANT:
			return farm.nearest_plot(Plot.State.EMPTY, self) if Game.seeds > 0 else null
		Act.Type.CHOP:
			return farm.nearest_plot(Plot.State.SAPLING, self)
	return null

func _wander(delta: float) -> void:
	if _wander_wait > 0.0:
		_wander_wait -= delta
		set_move_input(Vector2.ZERO)
		return
	var to_point := _wander_to - position
	if to_point.length() > 8.0:
		set_move_input(to_point)
		return
	_wander_wait = randf_range(1.0, 3.0)
	_wander_to = Grid.cell_to_world(Vector2i(randi_range(2, 17), randi_range(2, 9)))
