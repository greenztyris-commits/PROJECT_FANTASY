extends Control

@onready var craft: Button = $PanelContainer/Panel/HBoxContainer/Button
@onready var ingredients_container: Container = $PanelContainer/Panel/HBoxContainer

@export_dir var building_folder_path: String = "res://main_system/building/building_res/building/"

@export var recipe_data: BuildingData = null:
	set(value):
		recipe_data = value
		if is_node_ready():
			update_ui()
var is_building : bool = false
var required_mats: Dictionary = {}
var rep: Array = []

func _ready() -> void:
	if SignalBoot.has_signal("item_change"):
		SignalBoot.item_change.connect(check)
		

	if SignalBoot.has_signal("request_ui_check"):
		SignalBoot.request_ui_check.connect(check)

	SignalBoot.add_recipe_by_name.connect(building_res)

	if craft:
		if craft.pressed.is_connected(_on_build_button_pressed):
			craft.pressed.disconnect(_on_build_button_pressed)
		craft.pressed.connect(_on_build_button_pressed)
		
	update_ui()

func check() -> void:
	if recipe_data == null: 
		return
	if is_building:
		if craft: craft.disabled = true
		return
		
	var flag = []
	if ingredients_container:
		for child in ingredients_container.get_children():
			if child.has_method("check"):
				flag.append(child.check())
	
	if craft:
		if false in flag or flag.is_empty():
			craft.disabled = true
		else:
			craft.disabled = false

	var can_afford = true
	
	var mats: Dictionary = {}
	if "wood" in recipe_data and recipe_data.wood > 0: mats["wood"] = recipe_data.wood
	if "stone" in recipe_data and recipe_data.stone > 0: mats["stone"] = recipe_data.stone
	if "scrap" in recipe_data and recipe_data.scrap > 0: mats["scrap"] = recipe_data.scrap


	var target_tools = []
	if "tool" in recipe_data and recipe_data.tool and recipe_data.tool.size() > 0:
		target_tools = recipe_data.tool
	elif "required_tools" in recipe_data and recipe_data.required_tools and recipe_data.required_tools.size() > 0:
		target_tools = recipe_data.required_tools

	if target_tools.size() > 0 and target_tools[0] != null:
		var tool_name = target_tools[0].resource_path.get_file().get_basename().to_lower()
		if not ResManager.has_enough(tool_name, 1):
			can_afford = false


	for material_name in mats:
		var amount_needed = mats[material_name]
		if not ResManager.has_enough(material_name, amount_needed):
			can_afford = false
			break


	if can_afford:
		self.modulate = Color(0.5, 0.5, 0.5, 0.769) 
	else:
		self.modulate = Color(1.0, 1.0, 1.0, 1.0)
func building_res(recipe_name: Array) -> void:
	if recipe_name.is_empty():
		return
	var res_name = recipe_name[0]
	load_and_assign_building(res_name)

func load_and_assign_building(recipe_name: String) -> void:
	var folder = building_folder_path if building_folder_path.ends_with("/") else building_folder_path + "/"
	var full_path = folder + recipe_name + ".tres"
	
	if ResourceLoader.exists(full_path):
		var new_res = load(full_path) as BuildingData
		self.recipe_data = new_res 
	else:
		push_error("Building UI Error: Could not find building resource at " + full_path)

func update_ui() -> void:
	if not is_node_ready(): 
		return

	if recipe_data == null:
		required_mats = {}
		if craft: craft.disabled = true
		return

	required_mats.clear()
	if "wood" in recipe_data and recipe_data.wood > 0: required_mats["wood"] = recipe_data.wood
	if "stone" in recipe_data and recipe_data.stone > 0: required_mats["stone"] = recipe_data.stone
	if "scrap" in recipe_data and recipe_data.scrap > 0: required_mats["scrap"] = recipe_data.scrap

	if ingredients_container:
		var original_slots = []
		

		for child in ingredients_container.get_children():
			if child != craft:
				original_slots.append(child)
		

		for slot in original_slots:
			if "item" in slot:
				slot.item = null
			if slot.has_method("set_amount_needed"):
				slot.set_amount_needed(0)
		
		var index = 0


		for material_name in required_mats:
			if index < original_slots.size():
				var slot = original_slots[index]
				var resource_path = "res://player/inv/inv_ui/item/" + material_name + ".tres"
				if ResourceLoader.exists(resource_path):
					var mat_icon_res = load(resource_path)
					if "item" in slot:
						slot.item = mat_icon_res
				if slot.has_method("set_amount_needed"):
					slot.set_amount_needed(required_mats[material_name])
				index += 1


		var target_tools = []
		if "tool" in recipe_data and recipe_data.tool: 
			target_tools = recipe_data.tool
		elif "required_tools" in recipe_data and recipe_data.required_tools: 
			target_tools = recipe_data.required_tools


		if target_tools.size() > 0:
			for dynamic_tool in target_tools:
				if dynamic_tool != null:
					var slot
					if index < original_slots.size():
						slot = original_slots[index]
					else:
						
						slot = original_slots[0].duplicate()
						ingredients_container.add_child(slot)
						slot.set_meta("is_dynamic_tool_slot", true)
						
						
						var button_index = craft.get_index()
						ingredients_container.move_child(slot, button_index)
					
					if slot:
						if "item" in slot:
							slot.item = dynamic_tool
						if slot.has_method("set_amount_needed"):
							slot.set_amount_needed(1) 
						index -= 1
						
		
		for child in ingredients_container.get_children():
			if child.has_meta("is_dynamic_tool_slot") and child.item == null:
				child.queue_free()
	
	await get_tree().process_frame
	check()
func _on_build_button_pressed() -> void:
	if recipe_data == null:
		print("Select a building blueprint first!")
		return
	for i in rep:
		var ingredient_name: String = i.resource_path.get_file().get_basename()
		SignalBoot.item_removed.emit([ingredient_name])
		SignalBoot.add_items_by_name.emit([ingredient_name])
	print("Activating your original building preview placement tool for: ", recipe_data.name)


	var manager = get_tree().root.find_child("BuildingManager", true, false)
	if manager:
		manager.start_building(recipe_data)
	elif has_node("/root/BuildingManager"):
		get_node("/root/BuildingManager").start_building(recipe_data)
	else:
		BuildingManager.start_building(recipe_data)
		
