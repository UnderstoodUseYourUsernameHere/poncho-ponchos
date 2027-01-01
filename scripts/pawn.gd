class_name Pawn
extends Node2D

signal action_done(action: Act.Type)

@export var move_speed: float = 160.0

var facing: Vector2i = Vector2i.DOWN
var velocity: Vector2 = Vector2.ZERO
var farm: Farm
var can_cap: int = 4
var can_charges: int = 4
var basket_cap: int = 9
var basket: int = 0
var work_time_mult: float = 1.0
var current_action: Act.Type = Act.Type.NONE
var action_target: Interactable
var action_elapsed: float = 0.0
var action_duration: float = 0.0

func set_move_input(dir: Vector2) -> void:
	if dir == Vector2.ZERO or is_busy():
		velocity = Vector2.ZERO
		return
	velocity = dir.normalized() * move_speed
	facing = to_facing(dir)

func _physics_process(delta: float) -> void:
	if is_busy():
		action_elapsed += delta
		queue_redraw()
		if action_elapsed >= action_duration:
			_finish_action()
		return
	if velocity == Vector2.ZERO:
		return
	global_position += velocity * delta
	_clamp_to_farm()

func cell() -> Vector2i:
	return Grid.world_to_cell(global_position)

func target_cell() -> Vector2i:
	return cell() + facing

func is_busy() -> bool:
	return current_action != Act.Type.NONE

func peek_action(at: Vector2i) -> Act.Type:
	var target := farm.get_at(at)
	return target.get_action(self) if target else Act.Type.NONE

func try_act(at: Vector2i) -> bool:
	if is_busy():
		return false
	var action := peek_action(at)
	if action == Act.Type.NONE:
		return false
	current_action = action
	action_target = farm.get_at(at)
	action_elapsed = 0.0
	action_duration = Act.DURATION[action] * work_time_mult
	velocity = Vector2.ZERO
	return true

func new_year() -> void:
	current_action = Act.Type.NONE
	action_target = null
	velocity = Vector2.ZERO
	can_charges = can_cap
	basket = 0
	queue_redraw()
	

func _finish_action() -> void:
	var action := current_action
	current_action = Act.Type.NONE
	queue_redraw()
	if action_target.get_action(self) == action:
		action_target.perform(self, action)
		action_done.emit(action)

func _draw() -> void:
	if not is_busy():
		return
	var t := clampf(action_elapsed / maxf(action_duration, 0.01), 0.0, 1.0)
	draw_rect(Rect2(-20, -60, 40, 6), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(-20, -60, 40 * t, 6), Color("#ffe34d"))

static func to_facing(dir: Vector2) -> Vector2i:
	if absf(dir.x) >= absf(dir.y):
		return Vector2i.RIGHT if dir.x > 0.0 else Vector2i.LEFT
	return Vector2i.DOWN if dir.y > 0.0 else Vector2i.UP

func _clamp_to_farm() -> void:
	var m := 16.0
	global_position.x = clampf(global_position.x, m, Grid.COLS * Grid.CELL - m)
	global_position.y = clampf(global_position.y, m, Grid.ROWS * Grid.CELL - m)
	
