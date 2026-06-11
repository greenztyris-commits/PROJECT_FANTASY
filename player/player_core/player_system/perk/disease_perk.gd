extends PanelContainer
@export var perk : statusData = null
@onready var sprite_2d: TextureRect = $Panel/TextureRect

func _ready() -> void:
	if perk is statusData:
		visual_perk(perk)
	pass

func _on_mouse_entered() -> void:
	if perk == null:
		StatusPop.perk_pop_up(Rect2i(Vector2i(global_position), Vector2i(size)), perk)
		return


func _on_mouse_exited() -> void:
	StatusPop.hide()
	pass
	
func visual_perk(new_perk: statusData):
	perk = new_perk 
	if has_node("Panel/TextureRect"):
		sprite_2d.texture = perk.texture
