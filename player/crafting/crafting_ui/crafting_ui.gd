extends Control

@onready var v_box_container: VBoxContainer = %VBoxContainer
const CRAFTING_RESOURCE_PATH ="res://player/crafting/crafting_recipe/"
const CRAFTING_PERK_SCENE = preload("res://player/crafting/craft_slot/schematic_slot.tscn")
@onready var all: TextureRect = $Panel/quick_sort/VBoxContainer/all
@onready var armory: TextureRect = $Panel/quick_sort/VBoxContainer/armory
@onready var tool: TextureRect = $Panel/quick_sort/VBoxContainer/tool
@onready var building: TextureRect = $Panel/quick_sort/VBoxContainer/building
@onready var food: TextureRect = $Panel/quick_sort/VBoxContainer/food
var unlocked_recipes: Array[String] 

func _ready() -> void:
	SignalBoot.crafting_un.connect(_on_recipe_unlocked)
	SignalBoot._add_recipe.connect(mass_spawn)
	

	all.modulate = Color(1.4, 1.4, 1.4, 1.4)

func _on_recipe_unlocked(args: Array) -> void:
	if args.is_empty() or args[0] == null: 
		return
		
	var recipe_name: String = String(args[0]).strip_edges()
	
	if recipe_name == "": 
		return
	if not unlocked_recipes.has(recipe_name):
		unlocked_recipes.append(recipe_name)
		print("🛠️ Crafting UI: Unlocked recipe registered -> ", recipe_name)
	
	add_recipe(recipe_name)

func mass_spawn():
	add_recipe("steel_axe")
	add_recipe("carrot_soup")
	add_recipe("steel_sword")
 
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

func filter_crafting_menu(category: String) -> void:
	if v_box_container == null: return

	for child in v_box_container.get_children():
		if "perk" in child and child.perk != null:
			var current_recipe: crafting = child.perk
			
			match category:
				"all":
					child.show()
				"armory":
					if current_recipe.recipe_type == 1: child.show() 
					else: child.hide()
				"food":
					if current_recipe.recipe_type == 2: child.show() 
					else: child.hide()
				"tool":
					if current_recipe.recipe_type == 3: child.show() 
					else: child.hide()
				"building":
					if current_recipe.recipe_type == 4: child.show() 
					else: child.hide()
		else:
			child.show()


func cancel_glow_up():
	all.modulate = Color(1.0, 1.0, 1.0, 1.0)
	armory.modulate = Color(1.0, 1.0, 1.0, 1.0)
	tool.modulate = Color(1.0, 1.0, 1.0, 1.0)
	building.modulate = Color(1.0, 1.0, 1.0, 1.0)
	food.modulate = Color(1.0, 1.0, 1.0, 1.0)




func _on_all_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		SfxManager.play_ui_sound("ui_click")
		cancel_glow_up() 
		filter_crafting_menu("all")
		all.modulate = Color(1.4, 1.4, 1.4, 1.4) 

func _on_armory_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		SfxManager.play_ui_sound("ui_click")
		cancel_glow_up()
		filter_crafting_menu("armory")
		armory.modulate = Color(1.4, 1.4, 1.4, 1.4)

func _on_tool_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		SfxManager.play_ui_sound("ui_click")
		cancel_glow_up()
		filter_crafting_menu("tool")
		tool.modulate = Color(1.4, 1.4, 1.4, 1.4)

func _on_building_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		SfxManager.play_ui_sound("ui_click")
		cancel_glow_up()
		filter_crafting_menu("building")
		building.modulate = Color(1.4, 1.4, 1.4, 1.4)

func _on_food_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		SfxManager.play_ui_sound("ui_click")
		cancel_glow_up()
		filter_crafting_menu("food")
		food.modulate = Color(1.4, 1.4, 1.4, 1.4)
