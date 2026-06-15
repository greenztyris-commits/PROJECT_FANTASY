extends Node2D

@onready var tree_sprite: Sprite2D =$Sprite2D2

@export var fade_alpha: float = 0.3
## How fast the fading animation blends in and out (in seconds)
@export var fade_duration: float = 0.25

func _ready() -> void:
	# Ensure our sprite starts completely visible
	tree_sprite.modulate.a = 1.0

func _on_opacity_zone_body_entered(body: Node2D) -> void:
	# Look for your player character entering the leafy boundary zone
	if body.is_in_group("player") or body.name == "Player":
		_animate_tree_opacity(fade_alpha)

func _on_opacity_zone_body_exited(body: Node2D) -> void:
	# Bring the tree back to solid appearance when the player leaves
	if body.is_in_group("player") or body.name == "Player":
		_animate_tree_opacity(1.0)

## Tweens the alpha channel smoothly over a fraction of a second
func _animate_tree_opacity(target_alpha: float) -> void:
	var tween = create_tween()
	# Tweens specifically the 'a' (Alpha/Transparency) property of the color vector
	tween.tween_property(tree_sprite, "modulate:a", target_alpha, fade_duration)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)
