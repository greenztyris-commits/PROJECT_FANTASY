extends Node
@onready var typing = $Typing
@onready var click = $clixk
@onready var sound_main: AudioStreamPlayer = $SoundMain


var  sound_playing: bool =false

func play_main():
	sound_main.play()

func stop_main():
	sound_main.stop()

func click_sound():
	click.play()
	sound_playing = true
	

func _on_clixk_finished():
	sound_playing = false
	
func typing_play():
		typing.play()


func typing_stop():
	typing.stop()
