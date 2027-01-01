class_name Player
extends Pawn

@onready var cursor: Node2D = $Cursor

func _ready() -> void:
	cursor.top_level = true
	cursor.z_index = 1

func _physics_process(delta: float) -> void:
	set_move_input(Input.get_vector("move_left", "move_right", "move_up", "move_down"))
	var at := target_cell()
	if Input.is_action_just_pressed("interact") \
	 or (Input.is_action_pressed("interact") and peek_action(at) != Act.Type.SHOP):
		try_act(at)
	super(delta)
	cursor.global_position = Grid.cell_to_world(target_cell())
