extends Node

# 📦 Preload your base world item scene (the physics container that displays on the floor)
const WORLD_ITEM_SCENE = preload("res://player/inv/world_item.tscn")
@export var respawn_interval_seconds: float = 60.0
@export_range(0.0, 1.0) var spawn_chance: float = 0.65

var item_pool_food: Array[String] = [
	"res://player/inv/inv_ui/item/carrot.tres",
	"res://player/inv/inv_ui/item/carrot_soup.tres"
	
]

var item_pool_resources: Array[String] = [
	"res://player/inv/inv_ui/item/stone.tres",
	"res://player/inv/inv_ui/item/wood.tres",
	"res://player/inv/inv_ui/item/scrap.tres",
	"res://player/inv/inv_ui/item/carrot_seed.tres",
	"res://player/inv/inv_ui/item/wool_sheet.tres"
	
]

var item_pool_weapons: Array[String] = [
	"res://player/inv/inv_ui/item/hamer.tres",
	"res://player/inv/inv_ui/item/steel_axe.tres",
	"res://player/inv/inv_ui/item/steel_pick.tres",
	"res://player/inv/inv_ui/item/saw.tres"
	
]

var respawn_timer: Timer

func _ready() -> void:
	# Build and configure the background clock component programmatically
	respawn_timer = Timer.new()
	respawn_timer.wait_time = respawn_interval_seconds
	respawn_timer.autostart = true
	respawn_timer.one_shot = false
	respawn_timer.timeout.connect(_on_respawn_timer_timeout)
	add_child(respawn_timer)


func spawn_loot_on_map() -> void:
	_check_and_respawn_items(true) 

#  The loop handler that runs every time the clock ticks down
func _on_respawn_timer_timeout() -> void:
	print("⏳ Respawn clock ticked. Checking for empty loot points...")
	_check_and_respawn_items(false)

# Analyzes map nodes and fills vacancies
func _check_and_respawn_items(force_spawn: bool = false) -> void:
	var spawn_points = get_tree().get_nodes_in_group("map_spawn_points")
	
	for marker in spawn_points:
		if not marker is ItemSpawnPoint: continue
		
		
		if not marker.is_empty(): continue
		
		# randf is the randomize for the func 
		if not force_spawn and randf() > spawn_chance:
			continue
			
		var chosen_tres_path = _get_random_item_path_from_category(marker.spawn_category)
		if chosen_tres_path == "": continue
		
		var loaded_data = load(chosen_tres_path) as ItemData
		if not loaded_data: continue
		
		# 📦 Create the item drop container
		var world_item = WORLD_ITEM_SCENE.instantiate()
		world_item.item_data = loaded_data
		world_item.global_position = marker.global_position
		
		#  Hand the node reference directly to the marker!
		marker.current_spawned_item = world_item
		
		get_tree().current_scene.add_child(world_item)
		print("✨ Respawned item: ", loaded_data.item_name, " at position: ", marker.global_position)

func _get_random_item_path_from_category(category: String) -> String:
	var combined_pool: Array[String] = []
	match category:
		"food": combined_pool = item_pool_food
		"medical": combined_pool = item_pool_resources
		"weapon": combined_pool = item_pool_weapons
		"all", _:
			combined_pool.append_array(item_pool_food)
			combined_pool.append_array(item_pool_resources)
			combined_pool.append_array(item_pool_weapons)
			
	if combined_pool.is_empty(): return ""
	return combined_pool[randi() % combined_pool.size()]
