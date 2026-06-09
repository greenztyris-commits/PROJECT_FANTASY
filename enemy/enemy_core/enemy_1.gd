extends CharacterBody2D
class_name Enemy

@export_category("Stats")
@export var enemy_heatlh: float = 2000
@export var base_damage: float 
@export  var movement_speed:float
@export var type: Array = ["Range","Malae"]
@export var state = Data.Enemy_state

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var detect: Area2D = $detect

func _ready() -> void:
	progress_bar.max_value = enemy_heatlh
	progress_bar.value = enemy_heatlh

func take_damage(amount: int) -> void:
	enemy_heatlh -= amount
	progress_bar.value = enemy_heatlh
	
	print(name, " took ", amount, " damage! Health remaining: ", enemy_heatlh)
	
	_play_hit_flash()
	
	if enemy_heatlh <= 0:
		_die()

func _play_hit_flash() -> void:
	var tween = create_tween()
	sprite_2d.modulate = Color(5.0, 0.3, 0.3, 1.0) 
	tween.tween_property(sprite_2d, "modulate", Color.WHITE, 0.15)


func _die() -> void:
	StatManager.add_resource("exp",1000)
	print("money is spnt")
	print(StatManager.get_amount("exp"))
	queue_free()
