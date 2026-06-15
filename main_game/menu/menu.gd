extends CanvasLayer

@onready var credits_2 = $credits2
@onready var main_menu_layer = $main_menu_layer
@onready var options_menu = $Options_menu
@onready var creddits_button = $creddits_button
@onready var sprite_2d = $Sprite2D
@onready var music = $Options_menu/music

@export var music_on = true

func _ready():
	credits_2.visible = false
	main_menu_layer.visible = true
	options_menu.visible = false
	sprite_2d.visible = true
	AudioManager.play_music()
	music_on = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass


func _on_credits_pressed(): #opens credit pop up
	credits_2.visible = true
	main_menu_layer.visible = false
	creddits_button.visible = false
	sprite_2d.visible = false



func _on_exet_2_pressed():  #closes credites
	credits_2.visible = false
	main_menu_layer.visible = true
	creddits_button.visible = true
	sprite_2d.visible = true




func _on_exit_pressed(): #guits game
	get_tree().quit()
	



func _on_options_pressed(): #opens menu
	options_menu.visible = true
	main_menu_layer.visible = false
	creddits_button.visible = false
	


func _on_new_game_pressed(): #new game
	AudioManager.mute_music()
	Engine.time_scale = 1
	get_tree().change_scene_to_file("res://scene/game_main.tscn")
	pass # Replace with function body.






func _on_music_pressed():
	if music_on == true:
		AudioManager.mute_music()
		music_on = false
		SignalBoot.muted.emit(true)
	elif music_on == false:
		AudioManager.play_music()
		SignalBoot.muted.emit(false)
		

func _on_back_pressed():
	main_menu_layer.visible = true
	options_menu.visible = false
	creddits_button.visible = true
