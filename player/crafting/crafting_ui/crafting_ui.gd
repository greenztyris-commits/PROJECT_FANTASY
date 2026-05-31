extends Control

@onready var v_box_container: VBoxContainer = %VBoxContainer
const CRAFTING_RESOURCE_PATH ="res://player/crafting/crafting_recipe/"
const CRAFTING_PERK_SCENE = preload("res://player/crafting/craft_slot/schematic_slot.tscn")


func _ready() -> void:
	SignalBoot._add_recipe.connect(func(): add_recipe("steel_axe"))
	pass
func add_recipe(resource_name: String):
	if v_box_container == null: return
	
	for existing_perk in get_tree().get_nodes_in_group("active_perks"):
		if existing_perk.get_meta("crafting_id") == resource_name:
			return 
	
	var full_path = CRAFTING_RESOURCE_PATH + resource_name + ".tres"
	var loaded_skill_data = load(full_path) as crafting
	
	if loaded_skill_data:
		
		var new_perk = CRAFTING_PERK_SCENE.instantiate()
		new_perk.add_to_group("active_perks")
		new_perk.set_meta("crafting_id", resource_name)
		new_perk.perk = loaded_skill_data
		v_box_container.add_child(new_perk)
			
		if new_perk.has_method("visual_perk"):
			new_perk.visual_perk(loaded_skill_data)


func _on_armory_gui_input(event: InputEvent) -> void:
	pass # Replace with function body.


func _on_tool_gui_input(event: InputEvent) -> void:
	pass # Replace with function body.


func _on_building_gui_input(event: InputEvent) -> void:
	pass # Replace with function body.


func _on_food_gui_input(event: InputEvent) -> void:
	pass # Replace with function body.
