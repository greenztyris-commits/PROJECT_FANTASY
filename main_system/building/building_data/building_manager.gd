extends Node2D
var current_preview = null
var res_data : BuildingData = null
@export var building_name: String

@export var cost : Dictionary={
	"materials": 50,
	"compound": 10
	}
var is_placing: bool = true

signal toggle_draw_mode(state: bool)
signal report_build_complete(cost: float)

func set_draw_mode(active: bool):
	toggle_draw_mode.emit(active)

signal placement(value: bool)
func _input(event):
	if event.is_action_pressed("left_mouse") and current_preview:
		if current_preview.can_place():
			place_building()
	elif event.is_action_pressed("right-mouse")and current_preview:
		cancel_placement()
		return
	

func cancel_placement():
	if is_placing:
		current_preview.queue_free() 
		is_placing = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		print("Placement Canceled")

func try_to_build() -> bool:
	if cost.is_empty():
		return true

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
	if data.cost:
		self.cost = data.cost
	
	var new_building = data.scene.instantiate()
	get_tree().current_scene.add_child(new_building)
	
	current_preview = new_building
	current_preview.is_preview = true
	placement.emit(false)
	
func place_building():
	if try_to_build():
		current_preview.is_preview = false
		current_preview.modulate = Color.WHITE 
		current_preview = null
		
		get_tree().call_group.call_deferred("nav_regions", "bake_navigation_polygon")
	else:
		print("Placement failed: Cannot afford.")
	placement.emit(true)
