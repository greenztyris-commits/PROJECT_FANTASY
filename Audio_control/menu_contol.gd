extends Node
@onready var typing = $Typing
@onready var click = $clixk

var  sound_playing: bool =false

func click_sound():
	click.play()
	sound_playing = true
	

func _on_clixk_finished():
	sound_playing = false
	
func typing_play():
		typing.play()


func typing_stop():
	typing.stop()
