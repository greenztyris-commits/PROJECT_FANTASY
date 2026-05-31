extends Control
func item_pop_up(slot: Rect2i,item: crafting):
	if item !=null:
		set_value(item)
	
	var mouse = get_global_mouse_position()
	var correction 
	var padding = 4
	if mouse.x<get_viewport_rect().size.x/2:
		correction = Vector2i(slot.size.x+padding,0)
	else:
		correction = -Vector2i(%mes_pop.size.x+padding,0)
	%mes_pop.popup(Rect2i(slot.position+correction,%mes_pop.size))
func perk_hide():
	%mes_pop.hide()
func set_value(perk : crafting):
	$PanelContainer/mes_pop/VBoxContainer/name.text = perk.recipe_name
	$PanelContainer/mes_pop/VBoxContainer/description.text = perk.description
	
