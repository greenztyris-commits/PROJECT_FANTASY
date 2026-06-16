extends Control
class_name DeathScene


@onready var respawn_button: Button = $Panel/Button

func _ready() -> void:
	
	if respawn_button:
		respawn_button.pressed.connect(_on_respawn_pressed)
	
	
	modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 1.5).set_trans(Tween.TRANS_SINE)

func _on_respawn_pressed() -> void:
	print("Clicked Respawn! Creating new player body...")
	
	ReManager.respawn_player()
	queue_free()


func _on_give_up_pressed() -> void:
	get_tree().change_scene_to_file("res://main_game/menu/menu.tscn")
	pass # Replace with function body.
