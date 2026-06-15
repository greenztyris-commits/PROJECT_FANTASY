extends Control


func _ready():
	MenuContol.typing_play()
	
	
 

func _on_tree_exited():
	MenuContol.typing_stop()
