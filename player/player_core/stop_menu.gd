extends CanvasLayer
@onready var menu_stop: CanvasLayer = $menu_stop
@onready var key_menu: CanvasLayer = $menu_stop/key_menu
@onready var option_menu: CanvasLayer = $option_menu
@onready var are_you_sure: CanvasLayer = $menu_stop/are_you_sure

func _ready() -> void:
	menu_stop.visible = false
	key_menu.visible = false
	option_menu.visible = false
	are_you_sure.visible= false
	SfxManager.play_music("ambience_day")

func _on_button_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	Engine.time_scale = 0
	menu_stop.visible = true
	pass # Replace with function body.


func _on_option_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	option_menu.visible = true
	pass # Replace with function body.


func _on_key_panel_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	key_menu.visible = true
	pass # Replace with function body.


func _on_end_game_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	are_you_sure.visible = true
	pass # Replace with function body.


func _on_exit_2_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	key_menu.visible = false
	pass # Replace with function body.

func _on_exit_1_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	Engine.time_scale = 1
	menu_stop.visible = false
	pass # Replace with function body.

func _on_music_togg_toggled(toggled_on: bool) -> void:
	if toggled_on:
		# 🟢 The player turned music ON: Play your looping track cleanly!
		SfxManager.play_music("ambience_day")
	else:
		# 🔴 The player turned music OFF: Stop the background music completely!
		SfxManager.stop_music()


func _on_sound_togg_toggled(toggled_on: bool) -> void:
	var want_to_mute = not toggled_on
	
	SfxManager.set_sound_muted(want_to_mute)
	if toggled_on:
		SfxManager.play_ui_sound("ui_click")
	pass # Replace with function body.


func _on_exist_3_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	option_menu.visible = false
	pass # Replace with function body.


func _on_no_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	are_you_sure.visible =false
	pass # Replace with function body.


func _on_yes_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	Engine.time_scale =1
	get_tree().quit()
	pass # Replace with function body.
