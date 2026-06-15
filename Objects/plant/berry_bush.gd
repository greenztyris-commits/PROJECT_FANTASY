extends Node2D
class_name BerryBush

@export_category("Harvest Settings")
@export var berry_give_amount: int = 3
@export var regrow_time_seconds: float = 30.0

@export_category("Visual Stages")
## Assign your sprite sheet textures in the Inspector window
@export var full_bush_texture: Texture2D
@export var empty_bush_texture: Texture2D

@onready var sprite: Sprite2D = $Sprite2D2
@onready var regrow_timer: Timer = $Timer

var player_in_range: bool = false
var has_berries: bool = true

func _ready() -> void:
	has_berries = true
	if full_bush_texture:
		sprite.texture = full_bush_texture
		
	# Setup our regrow timer properties safely
	regrow_timer.one_shot = true
	regrow_timer.wait_time = regrow_time_seconds
	regrow_timer.timeout.connect(_on_regrow_timer_timeout)

func _process(_delta: float) -> void:
	# Listen for the player pressing the interact key while standing close
	if player_in_range and has_berries and Input.is_action_just_pressed("interact"):
		harvest_berries()

## Handles harvesting execution
func harvest_berries() -> void:
	has_berries = false
	print("🍒 Berries harvested!")
	
	SignalBoot.add_items_by_name.emit(["berries"])
	ResManager.add_resource("wood",10)

	# Swap to the picked/empty texture look
	if empty_bush_texture:
		sprite.texture = empty_bush_texture
		
	
	var harvest_tween = create_tween()
	harvest_tween.tween_property(sprite, "scale", Vector2(1.2, 0.8), 0.1)
	harvest_tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.15)
	
	# Start the clock to regrow them
	regrow_timer.start()


func _on_regrow_timer_timeout() -> void:
	has_berries = true
	if full_bush_texture:
		sprite.texture = full_bush_texture
		
	# Small pop animation showing berries popped back in!
	var regrow_tween = create_tween()
	regrow_tween.tween_property(sprite, "scale", Vector2(0.9, 1.2), 0.1)
	regrow_tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.1)
	print("🌿 Berries have regrown on the bush!")


func _on_interaction_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = true
		

func _on_interaction_zone_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = false
