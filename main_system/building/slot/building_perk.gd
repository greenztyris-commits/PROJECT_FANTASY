extends PanelContainer

@onready var texture: TextureRect = $TextureRect
@onready var highlight_panel: Panel = $Panel

@export var perk: BuildingData = null

func _ready() -> void:
	self.gui_input.connect(_on_card_gui_input)
	
	if perk:
		visual_perk(perk)
	
func _on_mouse_entered() -> void:
	if not perk: return
	if highlight_panel: highlight_panel.modulate = Color(0.81, 0.751, 0.751, 1.0)
	BuildingPop.item_pop_up(Rect2i(Vector2i(global_position), Vector2i(size)), perk)

func _on_mouse_exited() -> void:
	if highlight_panel: highlight_panel.modulate = Color(1, 1, 1, 1)
	BuildingPop.perk_hide()

func visual_perk(new_perk: BuildingData) -> void:
	perk = new_perk 
	

	var name_label = get_node_or_null("Panel/Label") if has_node("Panel/Label") else get_node_or_null("Label")
	var tex_rect = get_node_or_null("Panel/TextureRect") if has_node("Panel/TextureRect") else texture
	
	if name_label and perk.name != "":
		name_label.text = perk.name
		
	if tex_rect and perk.texture:
		tex_rect.texture = perk.texture

func _on_card_gui_input(event: InputEvent) -> void:
	if not perk: return 

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		SfxManager.play_ui_sound("ui_click")
		SignalBoot.building_selected.emit(perk)
		
		var perk_name = perk.resource_path.get_file().get_basename()
		SignalBoot.add_recipe_by_name.emit([perk_name])
		
	
		SignalBoot.emit_signal.call_deferred("request_ui_check")
