@tool
class_name PlaceholderSprite2D
extends Sprite2D

@export var placeholder_color: Color = Color.MAGENTA:
	set(value):
		placeholder_color = value
		queue_redraw()

@export var placeholder_size: Vector2 = Vector2(64, 64):
	set(value):
		placeholder_size = value
		queue_redraw()

@export var outline_only: bool = false:
	set(value):
		outline_only = value
		queue_redraw()

func _ready() -> void:
	texture_changed.connect(queue_redraw)

func _draw() -> void:
	if texture != null:
		return
	var top_left := offset
	if centered:
		top_left -= placeholder_size * 0.5
	var rect := Rect2(top_left, placeholder_size)
	if outline_only:
		draw_rect(rect, placeholder_color, false, 3.0)
	else:
		draw_rect(rect, placeholder_color)
		draw_rect(rect, placeholder_color.darkened(0.35), false, 2.0)
