extends Control

# Target definition paths 
@onready var wood_value_label: Label = $Panel/Label/wood
@onready var stone_value_label: Label = $Panel/Label2/stone
@onready var scrap_value_label: Label = $Panel/Label3/scrap
@onready var all: TextureRect = $Panel/selection_panel/VBoxContainer/all
@onready var house: TextureRect = $Panel/selection_panel/VBoxContainer/house
@onready var furniture: TextureRect = $Panel/selection_panel/VBoxContainer/furniture
@onready var work_shop: TextureRect = $Panel/selection_panel/VBoxContainer/work_shop

@onready var wood_: Label = $Panel2/Label2/wood_
@onready var stone_: Label = $Panel2/Label3/stone_
@onready var scrap_: Label = $Panel2/Label4/scrap_
@onready var carrot_seed: Label = $Panel2/Label5/carrot_seed


@onready var ingredients_container: HBoxContainer = $PanelContainer/Panel/HBoxContainer
@onready var v_box_container: VBoxContainer = $Panel/building_panel/PanelContainer/ScrollContainer/VBoxContainer

const BUILDING_RESOURCE_PATH = "res://main_system/building/building_res/building/"
const BUILDING_PERK_SCENE = preload("res://main_system/building/slot/building_perk.tscn")
var unlocked_buildings: Array[String] = []
var required_mats: Dictionary = {}

func _ready() -> void:
	ui_start()
	SignalBoot.building_un.connect(_on_building_unlocked_from_load)
	ResManager.resource_changed.connect(ui_display)
	SignalBoot.building_selected.connect(building_cost_display)
	_clear_cost_display()
	add_recipe("bonfire")
	add_recipe("farming_plot")
	add_recipe("wooden_box")
	add_recipe("work_bench")

func building_cost_display(data: BuildingData):
	if data == null:
		_clear_cost_display()
		return
		

	if wood_value_label: wood_value_label.text = str(data.wood)
	if stone_value_label: stone_value_label.text = str(data.stone)
	if scrap_value_label: scrap_value_label.text = str(data.scrap)
	

	_update_label_color(wood_value_label, "wood", data.wood)
	_update_label_color(stone_value_label, "stone", data.stone)
	_update_label_color(scrap_value_label, "scrap", data.scrap)
	

	required_mats.clear()
	if data.wood > 0: required_mats["wood"] = data.wood
	if data.stone > 0: required_mats["stone"] = data.stone
	if data.scrap > 0: required_mats["scrap"] = data.scrap


	if ingredients_container:
		var slots = ingredients_container.get_children()
		for s in slots:
			if "item" in s: s.item = null
			if s.has_method("set_amount_needed"): s.set_amount_needed(0)
		
		var index = 0
		for mat_name in required_mats:
			if index < slots.size():
				var slot = slots[index]
				var path = "res://player/inv/inv_ui/item/" + mat_name + ".tres"
				if ResourceLoader.exists(path):
					slot.item = load(path) as ItemData
				if slot.has_method("set_amount_needed"):
					slot.set_amount_needed(required_mats[mat_name])
				index += 1
				
		if data.tool and data.tool.size() > 0:
			if index < slots.size():
				var slot = slots[index]
				slot.item = data.tool[0]
				if slot.has_method("set_amount_needed"):
					slot.set_amount_needed(1)
					
	
func ui_display(type: String,amount: float):
	match type :
		"wood": wood_.text = str(amount)
		"stone": stone_.text = str(amount)
		"scrap": scrap_.text = str(amount)
		"carrot_seed": carrot_seed.text = str(amount)
func ui_start():
	wood_.text = str(ResManager.get_amount("wood"))
	stone_.text = str(ResManager.get_amount("stone"))
	scrap_.text =str(ResManager.get_amount("scrap"))
	carrot_seed.text =str(ResManager.get_amount("carrot_seed"))



func _update_label_color(label_node: Label, resource_type: String, amount_needed: int) -> void:
	if label_node == null: return
	if ResManager.has_enough(resource_type, amount_needed):
		label_node.modulate = Color.GREEN
	else:
		label_node.modulate = Color.RED

func _clear_cost_display():
	if wood_value_label: wood_value_label.text = "0"
	if stone_value_label: stone_value_label.text = "0"
	if scrap_value_label: scrap_value_label.text = "0"

func add_recipe(resource_name: String):
	if v_box_container == null: return
	
	
	for existing_perk in get_tree().get_nodes_in_group("active_perks"):
		if existing_perk.get_meta("crafting_id") == resource_name:
			return 
	
	var full_path = BUILDING_RESOURCE_PATH + resource_name + ".tres"
	
	
	if not ResourceLoader.exists(full_path):
		print("CRITICAL: Construction asset path could not be found at -> ", full_path)
		return
		
	var loaded_skill_data = load(full_path) as BuildingData
	if loaded_skill_data:
		var new_perk = BUILDING_PERK_SCENE.instantiate()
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
			var current_recipe: BuildingData = child.perk
			
			match category:
				"all":
					child.show()
				"house":
					if current_recipe.building_type == 1: child.show() 
					else: child.hide()
				"furniture":
					if current_recipe.building_type == 2: child.show() 
					else: child.hide()
				"work_shop":
					if current_recipe.building_type == 3: child.show() 
					else: child.hide()
		else:
			child.show()


func cancel_glow_up():
	all.modulate = Color(1.0, 1.0, 1.0, 1.0)
	house.modulate = Color(1.0, 1.0, 1.0, 1.0)
	furniture.modulate = Color(1.0, 1.0, 1.0, 1.0)
	work_shop.modulate = Color(1.0, 1.0, 1.0, 1.0)



func _on_building_unlocked_from_load(args: Array) -> void:
	if args.is_empty() or args[0] == null: 
		return
		
	var recipe_name: String = String(args[0]).strip_edges()
	
	if recipe_name == "": 
		return
	if not unlocked_buildings.has(recipe_name):
		unlocked_buildings.append(recipe_name)
		print("🏗️ Building UI: Unlocked recipe registered -> ", recipe_name)
	

	add_recipe(recipe_name)


func _on_work_shop_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		SfxManager.play_ui_sound("ui_click")
		cancel_glow_up()
		filter_crafting_menu("work_shop")
		work_shop.modulate = Color(1.4, 1.4, 1.4, 1.4)
	pass # Replace with function body.


func _on_furniture_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		SfxManager.play_ui_sound("ui_click")
		cancel_glow_up()
		filter_crafting_menu("furniture")
		furniture.modulate = Color(1.4, 1.4, 1.4, 1.4)
	pass # Replace with function body.


func _on_house_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		SfxManager.play_ui_sound("ui_click")
		cancel_glow_up()
		filter_crafting_menu("house")
		house.modulate = Color(1.4, 1.4, 1.4, 1.4)
	pass # Replace with function body.


func _on_all_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		SfxManager.play_ui_sound("ui_click")
		cancel_glow_up()
		filter_crafting_menu("all")
		all.modulate = Color(1.4, 1.4, 1.4, 1.4) 
	pass # Replace with function body.
