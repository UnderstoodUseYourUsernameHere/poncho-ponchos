class_name Plot
extends Interactable

@onready var soil: PlaceholderSprite2D = $Soil
@onready var crop: PlaceholderSprite2D = $Crop

func _ready() -> void:
	crop.visible = false
