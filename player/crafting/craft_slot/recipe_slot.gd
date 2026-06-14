extends Control

@onready var texture_rect: TextureRect = $PanelContainer/HBoxContainer/craft/TextureRect
@onready var craft: Button = $PanelContainer/HBoxContainer/craft
@onready var ingredients_container: Container = $PanelContainer/HBoxContainer
@onready var craft_timer_label: Label = $PanelContainer/HBoxContainer/craft/Label

@export_dir var item_folder_path: String = "res://player/inv/inv_ui/item/"

@export var item: ItemData = null:
	set(value):
		item = value
		if is_node_ready():
			update_ui()

@export var recipe_data: crafting = null:
	set(value):
		recipe_data = value
		if is_node_ready():
			update_ui()


var current_craft_timer: float = 0.0
var is_crafting: bool = false
var rep: Array = []

func _ready() -> void:
	SignalBoot.add_recipe_by_name.connect(items_res)
	
	if craft_timer_label:
		craft_timer_label.text = ""
		craft_timer_label.hide()
		
	update_ui()

func _process(delta: float) -> void:
	if is_crafting:
		current_craft_timer -= delta
		
		if craft_timer_label:
			craft_timer_label.text = " %.1fs" % max(current_craft_timer, 0.0)
			
		if current_craft_timer <= 0.0:
			complete_crafting()
	else:
		
		check()

func items_res(item_names: Array) -> void:
	if item_names.is_empty() or is_crafting:
		return
	var item_name = item_names[0]
	load_and_assign_item(item_name)

func load_and_assign_item(item_name: String) -> void:
	var folder = item_folder_path if item_folder_path.ends_with("/") else item_folder_path + "/"
	var full_path = folder + item_name + ".tres"
	
	if ResourceLoader.exists(full_path):
		var new_res = load(full_path) as ItemData
		self.item = new_res 
	else:
		push_error("Crafting Error: Could not find resource at " + full_path)

func update_ui() -> void:
	if not is_node_ready() or is_crafting: 
		return

	if item == null:
		texture_rect.texture = null
		rep = []
		return
	
	rep.clear()
	if item.recipe and item.recipe is Array:
		for ingredient in item.recipe:
			if ingredient is ItemData:
				rep.append(ingredient)
				
	texture_rect.texture = item.texture
	
	if ingredients_container:
		var ingredient_slots = ingredients_container.get_children()
		
		for slot in ingredient_slots:
			if "item" in slot:
				slot.item = null
		
		for i in range(rep.size()):
			if i < ingredient_slots.size():
				if "item" in ingredient_slots[i]:
					ingredient_slots[i].item = rep[i]
	
	check()

func check() -> void:
	if is_crafting:
		craft.disabled = true
		return
		

	if item != null and "required_station" in item and item.required_station != "none":
		# Check if the needed station name is missing 
		if not SignalBoot.active_stations.has(item.required_station):
			craft.disabled = true
			return

	var flag = []
	if ingredients_container:
		for child in ingredients_container.get_children():
			if child.has_method("check"):
				flag.append(child.check())
	
	if false in flag or flag.is_empty():
		craft.disabled = true
	else:
		craft.disabled = false

func _on_craft_pressed() -> void:
	if not is_crafting and item != null:
		start_crafting()

func start_crafting() -> void:
	is_crafting = true
	craft.disabled = true 
	
	var craft_duration: float = 2.0
	if item and "craft_time" in item:
		craft_duration = item.craft_time
	
	current_craft_timer = craft_duration
	
	if craft_timer_label:
		craft_timer_label.text = "%.1fs" % craft_duration
		craft_timer_label.show()
	
	print("Crafting started...")

func complete_crafting() -> void:
	is_crafting = false
	
	if craft_timer_label:
		craft_timer_label.hide()
		craft_timer_label.text = ""
		
	for i in rep:
		var ingredient_name: String = i.resource_path.get_file().get_basename()
		SignalBoot.item_removed.emit([ingredient_name])
	
	var result_name: String = item.resource_path.get_file().get_basename()
	SignalBoot.add_items_by_name.emit([result_name])
	
	print("Crafting Complete! Generated: ", result_name)
	update_ui()
