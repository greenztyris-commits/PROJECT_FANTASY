extends VBoxContainer
func _ready() -> void:
	SignalBoot.item_change.connect(on_connect)

func on_connect():
	for recipe in get_children():
		recipe.check()
