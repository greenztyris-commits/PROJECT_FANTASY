extends Node

## The path to your LoadingScreen scene layout
const LOADING_SCREEN_PATH = "res://main_game/menu/loading/loading_scene.tscn"

var target_scene_path: String = ""
var loading_bar: ProgressBar = null
var progress_array: Array = []

func change_level(target_path: String) -> void:
	target_scene_path = target_path
	
	
	var loading_screen_scene = load(LOADING_SCREEN_PATH)
	if not loading_screen_scene:
		push_error("❌ Cannot find LoadingScreen file at: " + LOADING_SCREEN_PATH)
		return
		
	var loading_instance = loading_screen_scene.instantiate()
	
	
	loading_bar = loading_instance.find_child("LoadingBar", true, false) as ProgressBar
	
	if loading_bar:
		loading_bar.value = 0.0
	else:
		push_warning("⚠️ Warning: Could not find a ProgressBar named 'LoadingBar' inside the loading scene layout!")
	
	
	get_tree().root.add_child(loading_instance)
	get_tree().current_scene = loading_instance
	
	
	var error = ResourceLoader.load_threaded_request(target_scene_path)
	if error != OK:
		push_error("❌ ResourceLoader failed to find map path: " + target_scene_path)
		loading_instance.queue_free()
		return
		
	# Turn on our engine monitor loop
	set_process(true)

func _ready() -> void:
	
	set_process(false)

func _process(_delta: float) -> void:
	# Query Godot's threaded loader engine to see how far along the map asset is
	var status = ResourceLoader.load_threaded_get_status(target_scene_path, progress_array)
	
	match status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			# progress_array returns a fraction from 0.0 to 1.0, multiply by 100 for the bar percentages!
			if loading_bar and progress_array.size() > 0:
				loading_bar.value = progress_array[0] * 100.0
				
		ResourceLoader.THREAD_LOAD_LOADED:
			# The file is completely cooked into background memory!
			if loading_bar:
				loading_bar.value = 100.0
				
			# Turn off this monitor script loop
			set_process(false)
			
			# Extract the completed level packet and instantly instantiate it into live space
			var packed_scene = ResourceLoader.load_threaded_get(target_scene_path)
			get_tree().change_scene_to_packed(packed_scene)
			
			print("🌲 Map loading successful! Background thread closed.")
			
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("❌ Background thread crashed or file path corrupt.")
			set_process(false)
