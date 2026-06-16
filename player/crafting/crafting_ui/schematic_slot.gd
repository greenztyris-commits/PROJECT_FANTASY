extends PanelContainer

@onready var sprite_2d: TextureRect = $Panel/Sprite2D

@onready var label: Label =$Panel/Label
@onready var panel: Panel = $Panel

@export var perk: crafting = null

func _ready() -> void:
	if perk:
		visual_perk(perk)
	
func _on_mouse_entered() -> void:
	if not perk:
		return
	panel.modulate = Color(0.81, 0.751, 0.751, 1.0)
	CraftingPop.item_pop_up(Rect2i(Vector2i(global_position), Vector2i(size)), perk)

func _on_mouse_exited() -> void:
	panel.modulate = Color(1, 1, 1, 1)
	CraftingPop.perk_hide()

func visual_perk(new_perk: crafting) -> void:
	perk = new_perk 
	
	sprite_2d.texture = perk.texture
	label.text = perk.recipe_name

func _on_gui_input(event: InputEvent) -> void:
	if not perk: return 

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		SfxManager.play_ui_sound("ui_click")
		var perk_name = perk.resource_path.get_file().get_basename()
		
		
		SignalBoot.add_recipe_by_name.emit([perk_name])
