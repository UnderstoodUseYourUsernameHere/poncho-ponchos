class_name Station
extends Interactable

enum Kind { WELL, CRATE, RATTICUS }

@export var kind: Kind = Kind.WELL
@export var title: String = "Well"
@export var color: Color = Color.GRAY
@export var texture: Texture2D

@onready var sprite: PlaceholderSprite2D = $Sprite
@onready var label: Label = $Label

const SEED_BUNDLE := 6

func _ready() -> void:
	sprite.placeholder_color = color
	sprite.texture = texture
	label.text = title

func get_action(pawn: Pawn) -> Act.Type:
	match kind:
		Kind.WELL:
			return Act.Type.REFILL if pawn.can_charges < pawn.can_cap else Act.Type.NONE
		Kind.CRATE:
			return Act.Type.BANK if pawn.basket > 0 else Act.Type.NONE
		Kind.RATTICUS:
			return Act.Type.SHOP if pawn is Player and Game.berries > 0 else Act.Type.NONE
	return Act.Type.NONE

func perform(pawn: Pawn, action: Act.Type) -> void:
	match action:
		Act.Type.REFILL:
			pawn.can_charges = pawn.can_cap
		Act.Type.BANK:
			Game.berries += pawn.basket
			pawn.basket = 0
		Act.Type.SHOP:
			var amount := mini(SEED_BUNDLE, Game.berries)
			Game.berries -= amount
			Game.seeds += amount
