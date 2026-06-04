extends Node2D

@onready var sprite_2d: Sprite2D = $plant          
@onready var plot_of_land: Sprite2D = $plot_of_land 

enum PlotState { EMPTY, GROWING, MATURE }
var current_state: PlotState = PlotState.EMPTY

@export var current_crop: FarmingData = null
var current_stage: int = 0
var hours_grown_in_current_stage: int = 0


var is_done : bool = false

var farming_ui: CanvasLayer = null

func _ready() -> void:
	$"..".on_fininsh.connect(func(): is_done = true)

			

		
	if SignalBoot.has_signal("hour_pass"):
		SignalBoot.hour_pass.connect(_on_game_hour_passed)
		
	farming_ui = get_tree().root.find_child("FarmingUi", true, false)
	update_visuals()


func _on_game_hour_passed() -> void:
	if not is_done:
		return
		
	if current_state != PlotState.GROWING or current_crop == null:
		return

	var current_season: String = ""
	for child in get_tree().root.get_children():
		var found_clock = child.find_child("Control", true, false)
		if found_clock and found_clock.has_node("Label"):
			current_season = found_clock.get_node("Label").text
			break

	if current_season == "Winter":
		print(current_crop.crop_name, " growth is frozen due to Winter cold.")
		return

	hours_grown_in_current_stage += 1
	if hours_grown_in_current_stage >= current_crop.time_per_stage:
		advance_stage()

func advance_stage() -> void:
	hours_grown_in_current_stage = 0
	current_stage += 1
	
	if current_stage >= current_crop.growth_textures.size() - 1:
		current_stage = current_crop.growth_textures.size() - 1
		current_state = PlotState.MATURE
		print(current_crop.crop_name, " is mature!")
	update_visuals()


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if not is_done:
		return
		
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		handle_interaction()

func handle_interaction() -> void:
	var current_season: String = ""
	for child in get_tree().root.get_children():
		var found_clock = child.find_child("Control", true, false)
		if found_clock and found_clock.has_node("Label"):
			current_season = found_clock.get_node("Label").text
			break

	match current_state:
		PlotState.EMPTY:
			if current_season == "Winter":
				print("Too cold to plant!")
				return
				
			if farming_ui:
				if farming_ui.has_method("open_selector"):
					farming_ui.open_selector(self)
				else:
					print("Error: FarmingUi lacks open_selector()")
			else:
				print("Error: FarmingUi node not found in scene layers!")
				
		PlotState.MATURE:
			ResManager.add_resource("carrot_seed",4)
			harvest()


func _on_seed_selected_from_menu(chosen_seed_name: String) -> void:

	if not is_done or current_state != PlotState.EMPTY: 
		return
	
	if ResManager.has_enough(chosen_seed_name, 1):
		var crop_base_name = chosen_seed_name.replace("_seeds", "").replace("_seed", "")
		var dynamic_path = "res://main_system/farming/crop_res/" + crop_base_name + ".tres"
		
		if ResourceLoader.exists(dynamic_path):
			var crop_res = load(dynamic_path) as FarmingData
			ResManager.spend_resource(chosen_seed_name,1)
			start_growing(crop_res)
			print("Successfully planted choice: ", crop_base_name)
		else:
			push_error("Farming Error: Missing profile asset at " + dynamic_path)

func start_growing(crop: FarmingData) -> void:
	if crop == null or crop.growth_textures.is_empty(): return
	current_crop = crop
	current_stage = 0
	hours_grown_in_current_stage = 0
	current_state = PlotState.GROWING
	update_visuals()

func harvest() -> void:
	if current_crop == null: return
	var drop_amount: int = randi_range(current_crop.min_reward_amount, current_crop.max_reward_amount)

	for i in range(drop_amount):
		SignalBoot.add_items_by_name.emit([current_crop.reward_item_name])
		
	current_crop = null
	current_stage = 0
	hours_grown_in_current_stage = 0
	current_state = PlotState.EMPTY
	update_visuals()

func update_visuals() -> void:
	if current_crop == null or current_state == PlotState.EMPTY:
		sprite_2d.texture = null
		return
	if current_stage < current_crop.growth_textures.size():
		sprite_2d.texture = current_crop.growth_textures[current_stage]

func _on_area_2d_mouse_entered() -> void:
	if not is_done: return
	
	sprite_2d.modulate = Color(1.4, 1.4, 1.4, 1.4)
	plot_of_land.modulate = Color(1.4, 1.4, 1.4, 1.4)

func _on_area_2d_mouse_exited() -> void:
	if not is_done: return
	
	sprite_2d.modulate = Color(1.0, 1.0, 1.0, 1.0)
	plot_of_land.modulate = Color(1.0, 1.0, 1.0, 1.0)
