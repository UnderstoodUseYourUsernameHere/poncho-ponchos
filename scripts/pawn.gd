class_name Pawn
extends Node2D

@export var move_speed: float = 160.0

var facing: Vector2i = Vector2i.DOWN
var velocity: Vector2 = Vector2.ZERO

func set_move_input(dir: Vector2) -> void:
	if dir == Vector2.ZERO:
		velocity = Vector2.ZERO
		return
	velocity = dir.normalized() * move_speed
	facing = to_facing(dir)

func _physics_process(delta: float) -> void:
	if velocity == Vector2.ZERO:
		return
	global_position += velocity * delta
	_clamp_to_farm()

func cell() -> Vector2i:
	return Grid.world_to_cell(global_position)

func target_cell() -> Vector2i:
	return cell() + facing

static func to_facing(dir: Vector2) -> Vector2i:
	if absf(dir.x) >= absf(dir.y):
		return Vector2i.RIGHT if dir.x > 0.0 else Vector2i.LEFT
	return Vector2i.DOWN if dir.y > 0.0 else Vector2i.UP

func _clamp_to_farm() -> void:
	var m := 16.0
	global_position.x = clampf(global_position.x, m, Grid.COLS * Grid.CELL - m)
	global_position.y = clampf(global_position.y, m, Grid.ROWS * Grid.CELL - m)
	
