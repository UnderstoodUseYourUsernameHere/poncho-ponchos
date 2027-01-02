extends Node

signal year_ended

const YEAR_LENGTH := 90.0
const JOBS: Array = [Act.Type.HARVEST, Act.Type.WATER, Act.Type.PLANT, Act.Type.CHOP]

var year: int = 1
var seeds: int = 12
var berries: int = 0
var time_left: float = YEAR_LENGTH
var running: bool = false
var stats: Dictionary = {}

func _process(delta: float) -> void:
	if not running:
		return
	time_left = maxf(time_left - delta, 0.0)
	if time_left == 0.0:
		running = false
		year_ended.emit()

func start_year() -> void:
	time_left = YEAR_LENGTH
	stats = {}
	for job in JOBS:
		stats[job] = 0
	running = true

func record(action: Act.Type) -> void:
	if stats.has(action):
		stats[action] += 1

func favorite_job() -> Act.Type:
	var best: Act.Type = Act.Type.NONE
	var best_count := 0
	for job in JOBS:
		if stats.get(job, 0) > best_count:
			best = job
			best_count = stats[job]
	return best	
