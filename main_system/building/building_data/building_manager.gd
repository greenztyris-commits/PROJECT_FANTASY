extends Node2D

var current_preview = null
var res_data : BuildingData = null
@export var building_name: String
@export var cost : Dictionary = {}
var is_placing: bool = false

signal toggle_draw_mode(state: bool)
signal report_build_complete(cost: float)
signal placement(value: bool)

func set_draw_mode(active: bool):
	toggle_draw_mode.emit(active)


func _input(event):
	if event.is_action_pressed("mouse_left") and current_preview and is_placing:
		if current_preview.has_method("can_place") and current_preview.can_place():
			place_building()
		elif not current_preview.has_method("can_place"):
			# Fallback fallback if your sub scene doesn't use a validation method yet
			place_building()
			
	elif event.is_action_pressed("mouse_right") and current_preview and is_placing:
		cancel_placement()

func cancel_placement():
	if current_preview:
		current_preview.queue_free() 
		current_preview = null
	is_placing = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	print("Placement Canceled")

func try_to_build() -> bool:
	if cost.is_empty():
		return true

	# Cycle 1: Check if player has enough materials
	for resource_name in cost:
		var amount_needed = cost[resource_name]
		if not ResManager.has_enough(resource_name, amount_needed):
			var panel = get_tree().root.find_child("EventPanel", true, false)
			if panel:
				panel.log_message("Insufficient " + resource_name)
			return false
			
	for resource_name in cost:
		ResManager.spend_resource(resource_name, cost[resource_name])
	
	return true


func start_building(data: BuildingData):
	if current_preview:
		current_preview.queue_free()
	
	res_data = data 
	building_name = data.name
	

	cost.clear()
	
	
	if data.wood > 0: cost["wood"] = data.wood
	if data.stone > 0: cost["stone"] = data.stone
	if data.scrap > 0: cost["scrap"] = data.scrap
	
	
	if data.scene_to_place:
		var new_building = data.scene_to_place.instantiate()
		get_tree().current_scene.add_child(new_building)
		
		current_preview = new_building
		if "is_preview" in current_preview:
			current_preview.is_preview = true
			
		is_placing = true
		placement.emit(false)
	else:
		push_error("Building System Error: scene_to_place is unassigned on resource " + data.name)

func place_building():
	if try_to_build():
		if current_preview:
			if "is_preview" in current_preview:
				current_preview.is_preview = false
			current_preview.modulate = Color.WHITE 
			current_preview = null
		
		is_placing = false
		get_tree().call_group.call_deferred("nav_regions", "bake_navigation_polygon")
		placement.emit(true)
	else:
		print("Placement failed: Cannot afford material costs.")
