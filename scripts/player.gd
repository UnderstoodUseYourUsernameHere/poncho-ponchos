class_name Player
extends Pawn

@onready var cursor: Node2D = $Cursor

func _ready() -> void:
	cursor.top_level = true
	cursor.z_index = 1

func _physics_process(delta: float) -> void:
	set_move_input(Input.get_vector("move_left", "move_right", "move_up", "move_down"))
	super(delta)
	cursor.global_position = Grid.cell_to_world(target_cell())
