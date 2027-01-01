class_name Interactable
extends Node2D

var cell: Vector2i

func get_action(_pawn: Pawn) -> Act.Type:
	return Act.Type.NONE

func perform(_pawn: Pawn, _action: Act.Type) -> void:
	pass
