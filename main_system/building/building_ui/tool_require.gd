extends VBoxContainer

func _ready() -> void:
	
	SignalBoot.item_change.connect(on_connect)

func on_connect():
	for recipe in get_children():
		if recipe.has_method("check"):
			recipe.check()
