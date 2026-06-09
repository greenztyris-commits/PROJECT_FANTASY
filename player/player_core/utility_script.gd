extends Node2D
func emit_footstep():
	var loudness = 0
	
	if Input.is_action_pressed("run"):
		loudness = 2.0 # Running is louder!
	
	
