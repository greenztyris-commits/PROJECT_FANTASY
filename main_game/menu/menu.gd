extends CanvasLayer

@onready var main_menu: CanvasLayer = $main_menu
@onready var option_menu: CanvasLayer = $main_menu/option_menu
@onready var credit_menu: CanvasLayer = $main_menu/credit_menu


func _ready() -> void:
	option_menu.visible= false
	credit_menu.visible = false
	SfxManager.play_music("main_music")




func _on_exist_1_pressed() -> void:
	MenuContol.click_sound()
	option_menu.visible = false
	pass # Replace with function body.


func _on_exist_2_pressed() -> void:
	MenuContol.click_sound()
	credit_menu.visible = false
	pass # Replace with function body.


func _on_option_pressed() -> void:
	MenuContol.click_sound()
	option_menu.visible = true
	pass # Replace with function body.


func _on_play_pressed() -> void:
	main_menu.visible= false
	MenuContol.click_sound()
	TransitionScene.change_level("res://main_game/env/world.tscn")
	
	pass # Replace with function body.


func _on_quit_pressed() -> void:
	MenuContol.click_sound()
	get_tree().quit()
	pass # Replace with function body.


func _on_credit_pressed() -> void:
	MenuContol.click_sound()
	credit_menu.visible = true
	pass # Replace with function body.



func _on_music_togg_toggled(toggled_on: bool) -> void:
	var want_to_mute = not toggled_on
	
	if want_to_mute:
		SfxManager.stop_music()
	if toggled_on:
		SfxManager.play_ui_sound("main_music")
	pass # Replace with function body.


func _on_sound_togg_toggled(toggled_on: bool) -> void:
	var want_to_mute = not toggled_on
	
	SfxManager.set_sound_muted(want_to_mute)
	if toggled_on:
		SfxManager.play_ui_sound("ui_click")
	pass # Replace with function body.


func _on_music_volume_slider_value_changed(value: float) -> void:
	SfxManager.set_music_volume_linear(value)
