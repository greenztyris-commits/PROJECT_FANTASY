extends PanelContainer
@export var perk : skillResource = null
@onready var label: Label = $Panel/Label
@onready var sprite_2d: TextureRect = $Panel/TextureRect

func _ready() -> void:
	if perk is skillResource:
		visual_perk(perk)
	pass

func _on_mouse_entered() -> void:
	if perk == null:
		SkillPop.perk_pop_up(Rect2i(Vector2i(global_position), Vector2i(size)), perk)
		return


func _on_mouse_exited() -> void:
	SkillPop.hide()
	pass
	
func visual_perk(new_perk: skillResource):
	perk = new_perk 
	if has_node("Panel/TextureRect"):
		sprite_2d.texture = perk.texture
	if has_node("Panel/Label"):
		label.text = perk.skill_name
