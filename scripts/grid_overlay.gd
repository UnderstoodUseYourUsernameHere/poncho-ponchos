extends Node2D

func _ready() -> void:
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_grid"):
		visible = not visible

func _draw() -> void:
	var col := Color(1, 1, 1, 0.25)
	for x in Grid.COLS + 1:
		draw_line(Vector2(x * Grid.CELL, 0), Vector2(x * Grid.CELL, Grid.ROWS * Grid.CELL), col)
	for y in Grid.ROWS + 1:
		draw_line(Vector2(0, y * Grid.CELL), Vector2(Grid.COLS * Grid.CELL, y * Grid.CELL), col)
