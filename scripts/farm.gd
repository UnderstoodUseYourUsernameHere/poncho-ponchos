class_name Farm
extends Node2D

const FIELD_SIZES: Array[Vector2i] = [
	Vector2i(4, 3), Vector2i(6, 4), Vector2i(8, 5), Vector2i(10, 6), Vector2i(12, 7)
]
const FIELD_CENTER := Vector2i(10, 6)
const PLOT_SCENE := preload("res://scenes/plot.tscn")

var cells: Dictionary[Vector2i, Interactable] = {}
var plots: Array[Plot] = []
var tier: int = 0
var stations: Dictionary = {}
var claims: Dictionary[Vector2i, Pawn] = {}

func _ready() -> void:
	for child in get_children():
		if child is Station:
			_register(child, Grid.world_to_cell(child.position))
			stations[child.kind] = child
	expand_to(0)
	plots[0].plant()
	plots[1].plant()
	plots[1].water()
	plots[2].set_sapling(3)

func expand_to(new_tier: int) -> void:
	tier = clampi(new_tier, 0, FIELD_SIZES.size() - 1)
	var field: Vector2i = FIELD_SIZES[tier]
	var origin: Vector2i = FIELD_CENTER - field / 2
	for y in field.y:
		for x in field.x:
			var c := origin + Vector2i(x, y)
			if cells.has(c):
				continue
			var plot: Plot = PLOT_SCENE.instantiate()
			add_child(plot)
			_register(plot, c)
			plots.append(plot)

func get_at(c: Vector2i) -> Interactable:
	return cells.get(c)

func claim(c: Vector2i, pawn: Pawn) -> void:
	claims[c] = pawn

func release(pawn: Pawn) -> void:
	for c in claims.keys():
		if claims[c] == pawn:
			claims.erase(c)

func nearest_plot(state: Plot.State, pawn: Pawn) -> Plot:
	var best: Plot = null
	var best_dist := INF
	for plot in plots:
		if plot.state != state or claims.get(plot.cell, pawn) != pawn:
			continue
		var dist := pawn.position.distance_squared_to(plot.position)
		if dist < best_dist:
			best = plot
			best_dist = dist
	return best

func sprout_saplings(count: int) -> void:
	var empty: Array[Plot] = []
	for plot in plots:
		if plot.state == Plot.State.EMPTY:
			empty.append(plot)
	empty.shuffle()
	count = mini(count, mini(empty.size(), plots.size() / 2))
	for i in count:
		empty[i].set_sapling(randi_range(1, 2))

func winter_reset() -> void:
	for plot in plots:
		plot.clear()
		claims.clear()

func _register(item: Interactable, c: Vector2i) -> void:
	item.cell = c
	item.position = Grid.cell_to_world(c)
	cells[c] = item
	
