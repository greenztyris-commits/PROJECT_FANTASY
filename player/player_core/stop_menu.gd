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

func _on_button_pressed() -> void:
	Engine.time_scale = 0
	menu_stop.visible = true
	pass # Replace with function body.


func _on_option_pressed() -> void:
	option_menu.visible = true
	pass # Replace with function body.


func _on_key_panel_pressed() -> void:
	key_menu.visible = true
	pass # Replace with function body.


func _on_end_game_pressed() -> void:
	are_you_sure.visible = true
	pass # Replace with function body.


func _on_exit_2_pressed() -> void:
	key_menu.visible = false
	pass # Replace with function body.

func _on_exit_1_pressed() -> void:
	Engine.time_scale = 1
	menu_stop.visible = false
	pass # Replace with function body.

func _on_music_togg_toggled(toggled_on: bool) -> void:
	pass # Replace with function body.
func _on_sound_togg_toggled(toggled_on: bool) -> void:
	pass # Replace with function body.


func _on_exist_3_pressed() -> void:
	option_menu.visible = false
	pass # Replace with function body.


func _on_no_pressed() -> void:
	are_you_sure.visible =false
	pass # Replace with function body.


func _on_yes_pressed() -> void:
	Engine.time_scale =1
	get_tree().quit()
	pass # Replace with function body.
